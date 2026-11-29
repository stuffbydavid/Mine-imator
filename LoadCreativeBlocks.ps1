# Usage: .\LoadCreativeBlocks.ps1 <mcVersion> [-MinecraftPath <folder>]
# Reads creative blocks from an unobfuscated Minecraft Java Edition JAR.
# Updates the "blocks_build" entry in the matching .midata file under GmProject/.

param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._+-]*$')]
    [string] $mcVersion,
    [string] $MinecraftPath = (Join-Path $env:APPDATA '.minecraft')
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$jsonTokenPattern = '"(?:[^"\\]|\\.)*"|[{}\[\],:]|[^\s{}\[\],:]+'

class JavaReader {
    [byte[]] $Data
    [int] $Position
    static [System.Text.UTF8Encoding] $Utf8 = [System.Text.UTF8Encoding]::new($false, $true)

    JavaReader([byte[]] $data) {
        $this.Data = $data
    }

    [void] Check([int] $count) {
        if ($count -lt 0 -or $this.Position + [long] $count -gt $this.Data.Length) {
            throw 'Truncated Java class'
        }
    }

    [void] Skip([int] $count) {
        $this.Check($count)
        $this.Position += $count
    }

    [byte[]] ReadBytes([int] $count) {
        $this.Check($count)
        $value = [byte[]]::new($count)
        [Array]::Copy($this.Data, $this.Position, $value, 0, $count)
        $this.Position += $count
        return $value
    }

    [long] ReadNumber([int] $count) {
        $this.Check($count)
        $value = [long] 0
        for ($i = 0; $i -lt $count; $i++) {
            $value = ($value -shl 8) -bor $this.Data[$this.Position++]
        }
        return $value
    }

    [int] ReadInt() {
        $value = $this.ReadNumber(4)
        if ($value -ge 2147483648) { $value -= 4294967296 }
        return [int] $value
    }

    [string] ReadUtf8() {
        $count = [int] $this.ReadNumber(2)
        $offset = $this.Position
        $this.Skip($count)
        try {
            return [JavaReader]::Utf8.GetString($this.Data, $offset, $count)
        } catch [System.Text.DecoderFallbackException] {
            # Java uses modified UTF-8 for nulls and surrogate code units
        }

        $text = [System.Text.StringBuilder]::new()
        for ($i = $offset; $i -lt $this.Position; $i++) {
            $value = [int] $this.Data[$i]
            if (($value -band 0xe0) -eq 0xc0) {
                if ($i + 1 -ge $this.Position) { throw 'Truncated Java UTF-8 string' }
                $value = (($value -band 0x1f) -shl 6) -bor ($this.Data[++$i] -band 0x3f)
            } elseif (($value -band 0xf0) -eq 0xe0) {
                if ($i + 2 -ge $this.Position) { throw 'Truncated Java UTF-8 string' }
                $value = (($value -band 0x0f) -shl 12) -bor (($this.Data[++$i] -band 0x3f) -shl 6) -bor ($this.Data[++$i] -band 0x3f)
            } elseif ($value -ge 0x80) {
                throw 'Unsupported Java UTF-8 sequence'
            }
            [void] $text.Append([char] $value)
        }
        return $text.ToString()
    }
}

class JavaClass {
    static [int[]] $OperandSizes
    [object[]] $Pool
    [string[]] $Resolved
    [hashtable] $Methods
    [object[]] $Bootstraps
    [hashtable] $Cache

    JavaClass([byte[]] $data) {
        if ($null -eq [JavaClass]::OperandSizes) {
            $sizes = [int[]]::new(202)
            foreach ($opcode in @(16, 18, 188, 169) + (21..25) + (54..58)) { $sizes[$opcode] = 1 }
            foreach ($opcode in @(17, 19, 20, 132, 178, 179, 180, 181, 182, 183, 184, 187, 189, 192, 193, 198, 199) + (153..168)) { $sizes[$opcode] = 2 }
            $sizes[197] = 3
            foreach ($opcode in @(185, 186, 200, 201)) { $sizes[$opcode] = 4 }
            [JavaClass]::OperandSizes = $sizes
        }

        $reader = [JavaReader]::new($data)
        if ($reader.ReadNumber(4) -ne 3405691582) { throw 'Invalid Java class' }
        $reader.Skip(4)
        $this.Pool = [object[]]::new($reader.ReadNumber(2))
        $this.Resolved = [string[]]::new($this.Pool.Length)
        for ($index = 1; $index -lt $this.Pool.Length; $index++) {
            $tag = [int] $reader.ReadNumber(1)
            $value = $null
            switch ($tag) {
                1 { $value = $reader.ReadUtf8() }
                { $_ -in 3, 4 } { $reader.Skip(4) }
                { $_ -in 5, 6 } { $reader.Skip(8) }
                { $_ -in 7, 8, 16, 19, 20 } { $value = [int] $reader.ReadNumber(2) }
                { $_ -in 9, 10, 11, 12, 17, 18 } { $value = @([int] $reader.ReadNumber(2), [int] $reader.ReadNumber(2)) }
                15 { $value = @([int] $reader.ReadNumber(1), [int] $reader.ReadNumber(2)) }
                default { throw "Unsupported Java constant tag: $tag" }
            }
            $this.Pool[$index] = @{ Tag = $tag; Value = $value }
            if ($tag -in 5, 6) { $index++ }
        }

        $reader.Skip(6)
        $reader.Skip($reader.ReadNumber(2) * 2)
        [void] $this.ReadMembers($reader)
        $this.Methods = $this.ReadMembers($reader)
        $attributes = $this.ReadAttributes($reader)
        $bootstrapList = [System.Collections.Generic.List[object]]::new()
        if ($attributes.ContainsKey('BootstrapMethods')) {
            $bootstrap = [JavaReader]::new($attributes['BootstrapMethods'])
            $count = $bootstrap.ReadNumber(2)
            for ($i = 0; $i -lt $count; $i++) {
                $bootstrap.Skip(2)
                $arguments = [int[]]::new($bootstrap.ReadNumber(2))
                for ($j = 0; $j -lt $arguments.Length; $j++) {
                    $arguments[$j] = $bootstrap.ReadNumber(2)
                }
                $bootstrapList.Add($arguments)
            }
        }
        $this.Bootstraps = $bootstrapList.ToArray()
        $this.Cache = @{}
    }

    [hashtable] ReadAttributes([JavaReader] $reader) {
        $attributes = @{}
        $count = $reader.ReadNumber(2)
        for ($i = 0; $i -lt $count; $i++) {
            $name = $this.Resolve($reader.ReadNumber(2))
            $attributes[$name] = $reader.ReadBytes($reader.ReadNumber(4))
        }
        return $attributes
    }

    [hashtable] ReadMembers([JavaReader] $reader) {
        $members = @{}
        $count = $reader.ReadNumber(2)
        for ($i = 0; $i -lt $count; $i++) {
            $reader.Skip(2)
            $name = $this.Resolve($reader.ReadNumber(2))
            $reader.Skip(2)
            $attributes = $this.ReadAttributes($reader)
            if (-not $members.ContainsKey($name)) {
                $members[$name] = [System.Collections.Generic.List[object]]::new()
            }
            $members[$name].Add($attributes['Code'])
        }
        return $members
    }

    [string] Resolve([int] $index) {
        if ($null -ne $this.Resolved[$index]) { return $this.Resolved[$index] }
        $constant = $this.Pool[$index]
        $value = $constant.Value
        $text = ''
        switch ($constant.Tag) {
            1 { $text = $value }
            { $_ -in 7, 8, 16 } { $text = $this.Resolve($value) }
            { $_ -in 9, 10, 11 } { $text = $this.Resolve($value[0]) + '.' + $this.Resolve($value[1]) }
            12 { $text = $this.Resolve($value[0]) + ':' + $this.Resolve($value[1]) }
            18 { $text = $this.Resolve($value[1]) }
        }
        $this.Resolved[$index] = $text
        return $text
    }

    [string] GetTarget([int] $index) {
        $target = ''
        foreach ($argument in $this.Bootstraps[$this.Pool[$index].Value[0]]) {
            if ($this.Pool[$argument].Tag -eq 15) {
                if ($target) { throw 'Unsupported Java lambda bootstrap' }
                $target = $this.Resolve($this.Pool[$argument].Value[1])
            }
        }
        return $target
    }

    [object[]] GetInstructions([string] $name) {
        if ($this.Cache.ContainsKey($name)) { return $this.Cache[$name] }
        if (-not $this.Methods.ContainsKey($name) -or $this.Methods[$name].Count -ne 1 -or $null -eq $this.Methods[$name][0]) {
            throw "Unsupported or missing Java method: $name"
        }
        $reader = [JavaReader]::new($this.Methods[$name][0])
        $reader.Skip(4)
        $code = [JavaReader]::new($reader.ReadBytes($reader.ReadNumber(4)))
        $result = [System.Collections.Generic.List[object]]::new()
        while ($code.Position -lt $code.Data.Length) {
            $opcode = [int] $code.ReadNumber(1)
            $offset = $code.Position
            if ($opcode -gt 201) { throw "Unsupported Java opcode: $opcode" }
            $size = [JavaClass]::OperandSizes[$opcode]
            if ($opcode -eq 196) {
                $code.Check(1)
                $size = if ($code.Data[$offset] -eq 132) { 5 } else { 3 }
            } elseif ($opcode -in 170, 171) {
                $code.Skip((4 - ($offset % 4)) % 4)
                $code.Skip(4)
                if ($opcode -eq 170) {
                    $low = $code.ReadInt()
                    $high = $code.ReadInt()
                    if ($high -lt $low) { throw 'Invalid Java tableswitch' }
                    $code.Skip(($high - [long] $low + 1) * 4)
                } else {
                    $count = $code.ReadInt()
                    if ($count -lt 0) { throw 'Invalid Java lookupswitch' }
                    $code.Skip([long] $count * 8)
                }
                $size = $code.Position - $offset
            }
            $code.Position = $offset
            $code.Check($size)
            $value = $target = ''
            if ($opcode -in 18, 19, 20, 178, 179, 180, 181, 182, 183, 184, 185, 186, 187, 189, 192, 193) {
                $indexSize = if ($opcode -eq 18) { 1 } else { 2 }
                $constantIndex = [int] $code.ReadNumber($indexSize)
                $value = $this.Resolve($constantIndex)
                if ($opcode -eq 186) { $target = $this.GetTarget($constantIndex) }
            }
            $code.Position = $offset
            $code.Skip($size)

            # Retain only references and control flow needed for extraction
            if ($value -or ($opcode -ge 153 -and $opcode -le 171) -or $opcode -in 198, 199, 200, 201) {
                $result.Add([PSCustomObject] @{ Opcode = $opcode; Value = $value; Target = $target })
            }
        }
        $this.Cache[$name] = $result.ToArray()
        return $this.Cache[$name]
    }

    [object[]] GetInitializers() {
        $initializers = [System.Collections.Generic.List[object]]::new()
        $segment = [System.Collections.Generic.List[object]]::new()
        foreach ($instruction in $this.GetInstructions('<clinit>')) {
            $segment.Add($instruction)
            if ($instruction.Opcode -eq 179) {
                $initializers.Add([PSCustomObject] @{ Field = $instruction.Value.Split(':')[0]; Instructions = $segment.ToArray() })
                $segment.Clear()
            }
        }
        return $initializers.ToArray()
    }
}

function Get-JarBytes {
    param([string] $Path)

    $entry = $jarArchive.GetEntry($Path)
    if ($null -eq $entry) { throw "Missing JAR entry: $Path (an unobfuscated vanilla JAR is required)" }
    $stream = $entry.Open()
    $memory = [System.IO.MemoryStream]::new()
    try {
        $stream.CopyTo($memory)
        return ,$memory.ToArray()
    } finally {
        $stream.Dispose()
        $memory.Dispose()
    }
}

function Get-JarJson {
    param([string] $Path)

    $bytes = Get-JarBytes $Path
    return ConvertFrom-Json -InputObject ([System.Text.Encoding]::UTF8.GetString($bytes))
}

function Get-JavaClass {
    param([string] $Name)

    if (-not $javaClasses.ContainsKey($Name)) {
        $javaClasses[$Name] = [JavaClass]::new((Get-JarBytes "$Name.class"))
    }
    return $javaClasses[$Name]
}

function Get-JavaLiterals {
    param([object[]] $Instructions)

    foreach ($instruction in $Instructions) {
        if ($instruction.Opcode -in 18, 19 -and $instruction.Value) { $instruction.Value }
    }
}

function Get-ItemRegistry {
    $references = @{}
    foreach ($name in @('BlockItemIds', 'ItemIds')) {
        $path = "net/minecraft/references/$name"
        foreach ($initializer in (Get-JavaClass $path).GetInitializers()) {
            $strings = @(Get-JavaLiterals $initializer.Instructions)
            $field = $initializer.Field
            $descriptor = $initializer.Instructions[-1].Value
            if ($descriptor.Contains('ColorCollection;')) {
                if ($strings.Count -ne 1 -or $colors.Count -ne 16) { throw "Unsupported color registry: $field" }
                $references[$field] = @($colors | ForEach-Object { $_ + '_' + $strings[0] })
            } elseif ($descriptor.Contains('WeatheringCopperCollection;')) {
                if ($strings.Count -ne 1 -and -not $field.EndsWith('.COPPER_BLOCK')) { throw "Unsupported copper registry: $field" }
                $base = if ($field.EndsWith('.COPPER_BLOCK')) { 'copper_block' } else { $strings[0] }
                $states = @('', 'exposed_', 'weathered_', 'oxidized_')
                $ids = @($states | ForEach-Object { $_ + $(if ($base -eq 'copper_block' -and $_) { 'copper' } else { $base }) })
                $references[$field] = $ids + @($ids | ForEach-Object { 'waxed_' + $_ })
            } elseif ($strings.Count) {
                $references[$field] = $strings[-1]
            }
        }
    }
    $items = @{}
    foreach ($initializer in (Get-JavaClass $itemPrefix.TrimEnd('.')).GetInitializers()) {
        $fields = @($initializer.Instructions.Where({ $_.Opcode -eq 178 -and $references.ContainsKey($_.Value.Split(':')[0]) }))
        if ($fields.Count -gt 1) { throw "Ambiguous item registry: $($initializer.Field)" }
        if ($fields.Count) { $items[$initializer.Field] = $references[$fields[0].Value.Split(':')[0]] }
    }
    return $items
}

function Get-SelectedItems {
    param([string] $Field, [object[]] $Following)

    if (-not $itemRegistry.ContainsKey($Field)) { throw "Cannot resolve item: $Field" }
    $ids = $itemRegistry[$Field]
    if ($ids -isnot [array]) { return $ids }
    $calls = ($Following | ForEach-Object { $_.Value }) -join "`n"
    if ($ids.Count -eq 16) {
        for ($i = 0; $i -lt $colors.Count; $i++) {
            if ($calls.Contains("ColorCollection.$($colors[$i]):")) { return $ids[$i] }
        }
        if (-not $calls.Contains('registerColoredItems:')) { throw "Unsupported color selection: $Field" }
    } elseif ($ids.Count -eq 8) {
        if ($calls.Contains('WeatheringCopperCollection.waxed:')) { $ids = $ids[4..7] }
        elseif ($calls.Contains('WeatheringCopperCollection.weathering:')) { $ids = $ids[0..3] }
        $states = @('unaffected', 'exposed', 'weathered', 'oxidized')
        for ($i = 0; $i -lt $states.Count; $i++) {
            if ($calls.Contains("ByState.$($states[$i]):")) {
                if ($ids.Count -ne 4) { throw "Missing copper state selection: $Field" }
                return $ids[$i]
            }
        }
        if (-not $calls.Contains('Collection.forEach:') -and -not $calls.Contains('ByState.forEach:')) { throw "Unsupported copper selection: $Field" }
    } else {
        throw "Unsupported item collection: $Field"
    }
    return $ids
}

function Get-ItemId {
    param([string] $Id)

    if ($Id -cnotmatch '^[a-z0-9_]+$' -or $null -eq $jarArchive.GetEntry("assets/minecraft/items/$Id.json")) { throw "Invalid or missing item asset: $Id" }
    return "minecraft:$Id"
}

function ConvertTo-CompactJson {
    param([object] $Value)

    return ConvertTo-Json -InputObject $Value -Depth 100 -Compress
}

function Get-PaintingTag {
    param([string] $Tag, [string[]] $Visited = @())

    if ($Tag -in $Visited) { throw "Recursive painting tag: $Tag" }
    $parts = $Tag.Split(':', 2)
    $data = Get-JarJson "data/$($parts[0])/tags/painting_variant/$($parts[1]).json"
    foreach ($value in $data.values) {
        $id = if ($value -is [string]) { $value } else { $value.id }
        $nested = $id.StartsWith('#')
        if ($nested) { $id = $id.Substring(1) }
        if (-not $id.Contains(':')) { $id = "minecraft:$id" }
        if ($nested) { Get-PaintingTag $id ($Visited + @($Tag)) } else { $id }
    }
}

function Get-PaintingEntries {
    $paintings = @(foreach ($id in @(Get-PaintingTag 'minecraft:placeable' | Select-Object -Unique)) {
        $parts = $id.Split(':', 2)
        $variant = Get-JarJson "data/$($parts[0])/painting_variant/$($parts[1]).json"
        [PSCustomObject] @{ Area = $variant.width * $variant.height; Width = $variant.width; Id = $id }
    })
    if (-not $paintings.Count) { throw 'No placeable painting variants found' }
    foreach ($painting in ($paintings | Sort-Object Area, Width, Id)) {
        $painting.Id.Replace(':', ':painting_')
    }
}

function Get-TabHelper {
    param([string] $Target)

    if (-not $Target.StartsWith($tabPrefix)) { throw "Unsupported creative-tab helper: $Target" }
    return $tabs.GetInstructions($Target.Substring($tabPrefix.Length).Split(':')[0])
}

function Get-CreativeInventory {
    $methods = @{}
    $category = $null
    foreach ($instruction in $bootstrap) {
        if ($instruction.Opcode -eq 178 -and $instruction.Value.StartsWith($tabPrefix)) {
            $key = $instruction.Value.Substring($tabPrefix.Length).Split(':')[0]
            $category = $categories[$key]
        } elseif ($category -and $instruction.Opcode -eq 186 -and $instruction.Value.Contains('CreativeModeTab$DisplayItemsGenerator;')) {
            if ($methods.ContainsKey($category)) { throw "Duplicate creative tab: $category" }
            $methods[$category] = @(Get-TabHelper $instruction.Target)
            $category = $null
        }
    }
    if ($methods.Count -ne 5) { throw 'Cannot locate all five creative tabs in this version' }
    $result = [ordered] @{}
    foreach ($category in $categories.Values) {
        $entries = $methods[$category]
        $rows = [System.Collections.Generic.List[string]]::new()
        $lastHelper = ''
        for ($i = 0; $i -lt $entries.Count; $i++) {
            $instruction = $entries[$i]
            if (($instruction.Opcode -ge 153 -and $instruction.Opcode -le 171) -or $instruction.Opcode -in 198, 199, 200, 201) { throw "Unsupported conditional creative-tab contents: $category" }
            if ($instruction.Opcode -eq 178 -and $instruction.Value.StartsWith($itemPrefix)) {
                $end = $i + 1
                while ($end -lt $entries.Count -and -not ($entries[$end].Opcode -eq 178 -and $entries[$end].Value.StartsWith($itemPrefix))) { $end++ }
                $following = if ($end -gt $i + 1) { $entries[($i + 1)..($end - 1)] } else { @() }
                foreach ($id in @(Get-SelectedItems $instruction.Value.Split(':')[0] $following)) {
                    if ($id -cne 'painting') { $rows.Add((Get-ItemId $id)) }
                }
            } elseif ($instruction.Opcode -eq 186) {
                $lastHelper = $instruction.Target
                if ($instruction.Target.StartsWith($tabPrefix)) {
                    $helper = @(Get-TabHelper $instruction.Target)
                    $calls = ($helper | ForEach-Object { $_.Value }) -join "`n"
                    if ($calls.Contains('.generatePresetPaintings:')) {
                        foreach ($painting in @(Get-PaintingEntries)) { $rows.Add($painting) }
                    } elseif (-not $calls.Contains('WeatheringCopperCollection.waxed:') -and -not $calls.Contains('WeatheringCopperCollection.weathering:')) { throw "Unsupported creative-tab lambda: $($instruction.Target)" }
                }
            } elseif ($instruction.Opcode -eq 184 -and $instruction.Value.StartsWith($tabPrefix)) {
                if ($instruction.Value.Contains('.copperBlockFamilies:')) {
                    $helper = @(Get-TabHelper $lastHelper)
                    $waxed = @($helper | Where-Object { $_.Value.Contains('WeatheringCopperCollection.waxed:') }).Count -gt 0
                    foreach ($call in $tabs.GetInstructions('copperBlockFamilies')) {
                        if ($call.Opcode -eq 178 -and $call.Value.StartsWith($itemPrefix)) {
                            $ids = $itemRegistry[$call.Value.Split(':')[0]]
                            if ($ids -isnot [array] -or $ids.Count -ne 8) { throw "Unsupported copper family: $($call.Value)" }
                            $selected = if ($waxed) { $ids[4..7] } else { $ids[0..3] }
                            foreach ($id in $selected) { $rows.Add((Get-ItemId $id)) }
                        }
                    }
                } elseif (-not $instruction.Value.Contains('.registerColoredItems:')) { throw "Unsupported creative-tab generator: $($instruction.Value)" }
            }
        }
        $unique = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
        foreach ($row in $rows) { if (-not $unique.Add($row)) { throw "Duplicate entry in ${category}: $row" } }
        if (-not $rows.Count) { throw "Empty creative tab: $category" }
        $result[$category] = $rows.ToArray()
    }
    return $result
}

function Get-JsonMembers {
    param([string] $Text)

    $tokens = [regex]::Matches($Text, $jsonTokenPattern)
    $depth = 0
    $key = $null
    for ($i = 0; $i -lt $tokens.Count; $i++) {
        $token = $tokens[$i].Value
        if ($depth -eq 1 -and $null -eq $key -and $token -ne '}') {
            $key = ConvertFrom-Json -InputObject $token
            if ($tokens[++$i].Value -ne ':') { throw 'Invalid JSON property separator' }
            $start = $tokens[++$i].Index
            $token = $tokens[$i].Value
        } elseif ($depth -eq 1 -and $null -ne $key -and $token -in ',', '}') {
            $previous = $tokens[$i - 1]
            [PSCustomObject] @{ Key = $key; Start = $start; End = $previous.Index + $previous.Length }
            $key = $null
        }
        if ($token -in '{', '[') { $depth++ }
        elseif ($token -in '}', ']') { $depth-- }
    }
}

function ConvertTo-IndentedJson {
    param([object] $Value, [string] $Indent)

    $compact = ConvertTo-CompactJson $Value
    $state = @{ Depth = 0 }
    return [regex]::Replace($compact, $jsonTokenPattern, [System.Text.RegularExpressions.MatchEvaluator] {
        param($match)

        $token = $match.Value
        if ($token -in '{', '[' -and $compact[$match.Index + 1] -notin '}', ']') {
            $state.Depth++
            return $token + "`n" + ($Indent * $state.Depth)
        }
        if ($token -in '}', ']' -and $compact[$match.Index - 1] -notin '{', '[') {
            $state.Depth--
            return "`n" + ($Indent * $state.Depth) + $token
        }
        if ($token -eq ',') { return ",`n" + ($Indent * $state.Depth) }
        if ($token -eq ':') { return ': ' }
        return $token
    })
}

function Update-Midata {
    param([string] $Path, [byte[]] $Original, [System.Collections.IDictionary] $Inventory)

    $utf8 = [System.Text.UTF8Encoding]::new($false, $true)
    $bom = if ($Original.Length -ge 3 -and $Original[0] -eq 239 -and $Original[1] -eq 187 -and $Original[2] -eq 191) { 3 } else { 0 }
    $text = $utf8.GetString($Original, $bom, $Original.Length - $bom)
    $data = ConvertFrom-Json -InputObject $text
    if ($data -isnot [PSCustomObject] -or $null -eq $data.PSObject.Properties['version'] -or $data.version -cne $mcVersion) { throw "The midata version does not match $mcVersion" }
    $updated = [ordered] @{}
    $existing = $data.PSObject.Properties['blocks_build']
    if ($null -ne $existing) {
        if ($existing.Value -isnot [PSCustomObject]) { throw 'blocks_build must be a JSON object' }
        foreach ($property in $existing.Value.PSObject.Properties) { $updated[$property.Name] = $property.Value }
    }
    foreach ($category in $Inventory.Keys) { $updated[$category] = $Inventory[$category] }
    $newline = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $indentMatch = [regex]::Match($text, '(?m)^([ \t]+)"')
    $indent = if ($indentMatch.Success) { $indentMatch.Groups[1].Value } else { "`t" }
    $rendered = (ConvertTo-IndentedJson $updated $indent).Replace("`n", $newline + $indent)
    $members = @(Get-JsonMembers $text)
    $spans = @($members | Where-Object { $_.Key -ceq 'blocks_build' })
    if ($spans.Count -gt 1) { throw 'Duplicate blocks_build properties in midata' }
    if ($spans.Count) {
        $replacement = $text.Substring(0, $spans[0].Start) + $rendered + $text.Substring($spans[0].End)
    } else {
        $offset = $text.LastIndexOf('}')
        $prefix = $text.Substring(0, $offset).TrimEnd()
        $separator = if ($members.Count) { ',' } else { '' }
        $replacement = $prefix + $separator + $newline + $indent + '"blocks_build": ' + $rendered + $newline + $text.Substring($offset)
    }
    $validated = ConvertFrom-Json -InputObject $replacement
    foreach ($category in $Inventory.Keys) {
        $actual = @($validated.blocks_build.PSObject.Properties[$category].Value)
        if ((ConvertTo-CompactJson $actual) -cne (ConvertTo-CompactJson $Inventory[$category])) { throw "Failed to validate updated category: $category" }
    }
    if ($replacement -ceq $text) { return $false }
    $encoded = $utf8.GetBytes($replacement)
    $output = [byte[]]::new($bom + $encoded.Length)
    [Array]::Copy($Original, 0, $output, 0, $bom)
    [Array]::Copy($encoded, 0, $output, $bom, $encoded.Length)
    $stream = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
    $reader = [System.IO.BinaryReader]::new($stream)
    try {
        $current = $reader.ReadBytes($stream.Length)
        if ([Convert]::ToBase64String($current) -cne [Convert]::ToBase64String($Original)) { throw 'The midata file changed during extraction; rerun the script' }
        $stream.Position = 0
        $stream.Write($output, 0, $output.Length)
        $stream.SetLength($output.Length)
        $stream.Flush()
    } finally {
        $reader.Dispose()
    }
    return $true
}

$dataPath = Join-Path $PSScriptRoot "GmProject/datafiles/Data/Minecraft/$mcVersion.midata"
$jarPath = Join-Path $MinecraftPath "versions/$mcVersion/$mcVersion.jar"
foreach ($path in @($dataPath, $jarPath)) {
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "File not found: $path" }
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$original = [System.IO.File]::ReadAllBytes($dataPath)
$jarArchive = [System.IO.Compression.ZipFile]::OpenRead($jarPath)
try {
    $javaClasses = @{}
    $itemPrefix = 'net/minecraft/world/item/Items.'
    $tabPrefix = 'net/minecraft/world/item/CreativeModeTabs.'
    $colorPrefix = 'net/minecraft/world/item/DyeColor.'
    $categories = [ordered] @{
        BUILDING_BLOCKS = 'building'
        COLORED_BLOCKS = 'colored'
        NATURAL_BLOCKS = 'natural'
        FUNCTIONAL_BLOCKS = 'functional'
        REDSTONE_BLOCKS = 'redstone'
    }
    $tabs = Get-JavaClass $tabPrefix.TrimEnd('.')
    $bootstrap = $tabs.GetInstructions('bootstrap')
    $colors = @($bootstrap | Where-Object { $_.Opcode -eq 178 -and $_.Value.StartsWith($colorPrefix) } | ForEach-Object { $_.Value.Substring($colorPrefix.Length).Split(':')[0].ToLowerInvariant() })
    $itemRegistry = Get-ItemRegistry
    $inventory = Get-CreativeInventory
    $changed = Update-Midata $dataPath $original $inventory
    if ($changed) { Write-Host "Updated $dataPath" } else { Write-Host "Already up to date: $dataPath" }
    $total = 0
    foreach ($category in $inventory.Keys) {
        Write-Host "  ${category}: $($inventory[$category].Count)"
        $total += $inventory[$category].Count
    }
    Write-Host "Total: $total"
} finally {
    $jarArchive.Dispose()
}
