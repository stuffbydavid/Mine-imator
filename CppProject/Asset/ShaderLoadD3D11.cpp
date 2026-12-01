#if OS_WINDOWS
#include "Shader.hpp"
#include "Render/GraphicsApiHandler.hpp"
#include "Render/Vertex.hpp"

namespace CppProject
{
    ID3D11InputLayout* Shader::d3dInputLayout[4] = { nullptr, nullptr, nullptr, nullptr };

    QMap<Shader::DataType, QString> Shader::dataTypeD3D11Map = {
        { Shader::INT, "int" },
        { Shader::FLOAT, "float" },
        { Shader::VEC2, "float2" },
        { Shader::VEC3, "float3" },
        { Shader::VEC4, "float4" },
        { Shader::MAT4, "float4x4" },
    };

	void Shader::LoadCodeD3D11(QString vsCode, QString fsCode, BoolType useCache)
	{
        fsCode.prepend("#define CPP_D3D 1\n");

        if (pointShader)
            vsCode.replace("if (_pointMultiview > 0)", "[branch] if (_pointMultiview > 0)");

        // Free resources
        releaseAndReset(d3dVertexShader);
        releaseAndReset(d3dPixelShader);
        releaseAndReset(d3dPointShader);
        releaseAndReset(d3dPointBuffer);
        releaseAndReset(d3dObjectBuffer);
        releaseAndReset(d3dStaticBuffer);
        deleteAndReset(samplerRepeatData);
        samplerRepeatDataSize = 0;

        // Find varyings, create Vars struct
        QString varsDecl = "struct Vars\n{\n\tfloat4 gl_Position : SV_POSITION;\n";
        auto varIt = GetRegex("(flat )?varying (.*?) (.*?)(\\[.*?\\])?;").globalMatch(vsCode);
        IntType varId = 0;
        while (varIt.hasNext())
        {
            QRegularExpressionMatch match = varIt.next();
            QString interMod = match.captured(1);
            QString typeName = match.captured(2);
            QString name = match.captured(3);
            QString arr = match.captured(4);

            if (!interMod.isEmpty())
                interMod = "nointerpolation ";

            varsDecl += "\t" + interMod + typeName + " " + name + arr + " : " + QString((char)('A' + varId++)) + ";\n";

            vsCode.replace(match.captured(0) + "\n", "");
            fsCode.replace(match.captured(0) + "\n", "");
            vsCode.replace(GetRegex("\\b" + name + "\\b"), "_vars." + name);
            fsCode.replace(GetRegex("\\b" + name + "\\b"), "_vars." + name);
        }
        vsCode.replace("gl_Position", "_vars.gl_Position");

        // Erase remaining unused varyings in fragment shader
        fsCode.replace(GetRegex("(flat )?varying .*? .*?;"), "");

        // Remove attributes, replace with Attrs struct
        vsCode.replace(GetRegex("attribute (.*?) (.*?);"), "");

        QString setAttrs = "", inputDecl = "", attrsDecl = "";
        switch (vertexFormat)
        {
            case PRIMITIVE:
            {
                inputDecl += "\tfloat3 Position : A;\n";
                inputDecl += "\tfloat4 Color : B;\n";
                inputDecl += "\tfloat2 TextureCoord : C;\n";
                attrsDecl = inputDecl;

                setAttrs += "\n\t_attrs.Position = _input.Position;";
                setAttrs += "\n\t_attrs.Color = _input.Color;";
                setAttrs += "\n\t_attrs.TextureCoord = _input.TextureCoord;";

                vsCode.replace(GetRegex("\\bin_Position\\b"), "_attrs.Position");
                vsCode.replace(GetRegex("\\bin_Colour\\b"), "_attrs.Color");
                vsCode.replace(GetRegex("\\bin_TextureCoord\\b"), "_attrs.TextureCoord");

                break;
            }

            case VERTEX_BUFFER:
            {
                inputDecl += "\tfloat3 Position : A;\n";
                inputDecl += "\tfloat2 TextureCoord: B;\n";
                inputDecl += "\tuint Data1: C;\n";
                inputDecl += "\tuint Data2: D;\n";
                inputDecl += "\tuint Tangent: E;\n";
                for (int i = 0; i < 4; i++)
                    inputDecl += "\tfloat4 Bend" + NumStr(i) + " : " + QString((char)('F' + i)) + ";\n";
                if (useBatching)
                    inputDecl += "\tuint InstanceID: SV_InstanceID;\n";

                attrsDecl += "\tfloat3 Position: A;\n";
                attrsDecl += "\tfloat2 TextureCoord: B;\n";
                attrsDecl += "\tfloat3 Normal: C;\n";
                attrsDecl += "\tfloat4 Custom: D;\n";
                attrsDecl += "\tfloat3 Tangent: E;\n";
                varsDecl += "\tnointerpolation uint _vObjIndex: " + QString((char)('A' + varId++)) + ";\n";

                setAttrs += "\n\t_attrs.Position = _input.Position;";
                setAttrs += "\n\t_attrs.TextureCoord = _input.TextureCoord;";
                setAttrs += "\n\t_attrs.Normal = " UNPACK_VERTEX_NORMAL("_input.Data1") ";";
                setAttrs += "\n\t_attrs.Custom = " UNPACK_VERTEX_CUSTOM("_input.Data2", "_input.Data1") ";";
                setAttrs += "\n\t_attrs.Tangent = " UNPACK_VERTEX_NORMAL("_input.Tangent") ";";
                setAttrs += "\n\t_vars._vObjIndex = _input.Data2 >> 16;";
                if (useBatching)
                    setAttrs += "\n\t_vars._vObjIndex += _input.InstanceID;";
                if (vsCode.contains("void applyBend("))
                    setAttrs += "\n\tapplyBend(_attrs.Position, _attrs.Normal, _attrs.Tangent, _attrs.Custom, _input.Bend0, _input.Bend1, _input.Bend2, _input.Bend3);";

                vsCode.replace(GetRegex("\\bin_Position\\b"), "_attrs.Position");
                vsCode.replace(GetRegex("\\bin_Normal\\b"), "_attrs.Normal");
                vsCode.replace(GetRegex("\\bin_TextureCoord\\b"), "_attrs.TextureCoord");
                vsCode.replace(GetRegex("\\bin_Custom\\b"), "_attrs.Custom");
                vsCode.replace(GetRegex("\\bin_Tangent\\b"), "_attrs.Tangent");

                break;
            }

            case WORLD:
            {
                inputDecl += "\tuint Pos : A;\n";
                inputDecl += "\tuint Data : B;\n";
                attrsDecl = inputDecl;
                setAttrs += "\n\t_attrs.Pos = _input.Pos;";
                setAttrs += "\n\t_attrs.Data = _input.Data;";

                vsCode.replace(GetRegex("\\bin_Pos\\b"), "_attrs.Pos");
                vsCode.replace(GetRegex("\\bin_Data\\b"), "_attrs.Data");

                break;
            }
        }

        inputDecl = "struct Input\n{\n" + inputDecl + "};\n\n";
        attrsDecl = "struct Attrs\n{\n" + attrsDecl + "};\n\n";
        varsDecl += "};\n\n";

        vsCode = varsDecl + inputDecl + attrsDecl + vsCode;
        fsCode = varsDecl + fsCode;

        // Replace main signature and add return value
        QRegularExpression mainMatch = GetRegex("void main\\(\\).*?\\n{(.*)}", QRegularExpression::DotMatchesEverythingOption);
        auto replaceMain = [&](QString& code, QString signature, QString setup, QString result)
        {
            QRegularExpressionMatch match = mainMatch.match(code);
            if (!match.hasMatch())
                return;

            QString body = match.captured(1);
            QString returnCode = result.isEmpty() ? "return;" : "return " + result + ";";
            body.replace(GetRegex("\\breturn\\s*;"), returnCode);
            code.replace(match.capturedStart(), match.capturedLength(),
                signature + "\n{\n\t" + setup + body + "\n\t" + returnCode + "\n}");
        };

        replaceMain(vsCode, "Vars main(Input _input)", "Vars _vars;\n\tAttrs _attrs;" + setAttrs, "_vars");

        if (depthOnly)
            replaceMain(fsCode, "void main(Vars _vars)", "", "");
        else
            replaceMain(fsCode, "PSOut main(Vars _vars)", "PSOut _out;", "_out");

        // Create fragment shader output
        numOutputs = depthOnly ? 0 : 1;
        fsCode.replace("gl_FragCoord", "_vars.gl_Position");
        fsCode.replace("gl_FragColor", "_out.Color0");

        auto fragDataIt = GetRegex("gl_FragData\\[(\\d)\\]").globalMatch(fsCode);
        while (fragDataIt.hasNext())
        {
            QRegularExpressionMatch match = fragDataIt.next();
            IntType num = (IntType)match.captured(1).toInt();
            numOutputs = std::max(numOutputs, num + 1);
            fsCode.replace(match.captured(0), "_out.Color" + NumStr(num));
        }

        QString poutDecl = "struct PSOut\n{\n";
        for (IntType i = 0; i < numOutputs; i++)
            poutDecl += "\tfloat4 Color" + NumStr(i) + " : SV_Target" + NumStr(i) + ";\n";
        poutDecl += "};\n\n";
        if (!depthOnly)
            fsCode = poutDecl + fsCode;

        // Process code
        auto processCode = [&](QString code, BoolType isVertex)
        {
            // Texture2D function to sample using UvRect uniform
            if (code.contains("texture2D("))
                code = "\n"
                    "float4 _sampleUvRect(Texture2D tex, SamplerState s, float4 uvRect, int repeatMode, float2 uv)\n"
                    "{\n"
                    "\tfloat2 lodUv = uvRect.xy + uv * uvRect.zw;\n"
                    "\tfloat2 derivX = ddx(lodUv);\n"
                    "\tfloat2 derivY = ddy(lodUv);\n"
                    "\tif (repeatMode > 0) uv = mod(uv, float2(1.0, 1.0));\n"
                    "\tuv = uvRect.xy + uv * uvRect.zw;\n"
                    "\tfloat4 color = tex.SampleGrad(s, uv, derivX, derivY);\n"
                    "\tif (repeatMode == 2)\n"
                    "\t{\n"
                    "\t\tuint width, height;\n"
                    "\t\ttex.GetDimensions(width, height);\n"
                    "\t\tfloat2 size = float2(width, height);\n"
                    "\t\tfloat2 dx = derivX * size, dy = derivY * size;\n"
                    "\t\tif (max(dot(dx, dx), dot(dy, dy)) <= 1.0)\n"
                    "\t\t{\n"
                    "\t\t\t// The sampler clamps to the gutter; blend with the opposite edge instead\n"
                    "\t\t\tfloat2 lo = uvRect.xy + 0.5 / size;\n"
                    "\t\t\tfloat2 hi = max(lo, uvRect.xy + uvRect.zw - 0.5 / size);\n"
                    "\t\t\tfloat2 inner = clamp(uv, lo, hi);\n"
                    "\t\t\tfloat2 weight = abs(uv - inner) * size;\n"
                    "\t\t\tfloat2 other = lerp(hi, lo, step(inner, uv));\n"
                    "\t\t\tif (weight.x > 0.0)\n"
                    "\t\t\t\tcolor = lerp(color, tex.SampleGrad(s, float2(other.x, inner.y), derivX, derivY), weight.x);\n"
                    "\t\t\tif (weight.y > 0.0)\n"
                    "\t\t\t{\n"
                    "\t\t\t\tfloat4 row = tex.SampleGrad(s, float2(inner.x, other.y), derivX, derivY);\n"
                    "\t\t\t\tif (weight.x > 0.0)\n"
                    "\t\t\t\t\trow = lerp(row, tex.SampleGrad(s, other, derivX, derivY), weight.x);\n"
                    "\t\t\t\tcolor = lerp(color, row, weight.y);\n"
                    "\t\t\t}\n"
                    "\t\t}\n"
                    "\t}\n"
                    "\treturn color;\n"
                    "}\n\n"
                    "// Optimized depth lookup\n"
                    "float4 _sampleDepth(Texture2D tex, SamplerState s, bool repeat, float2 uv)\n"
                    "{\n"
                    "\tfloat2 derivX = ddx(uv);\n"
                    "\tfloat2 derivY = ddy(uv);\n"
                    "\tif (repeat) uv = mod(uv, float2(1.0, 1.0));\n"
                    "\treturn tex.SampleGrad(s, uv, derivX, derivY);\n"
                    "}\n\n" + code;

            // Pro RegEx hacker way to replace M * expr with mul(M, expr), beats writing a GLSL parser
            QStringList matrices = gmMatrixUniformName;
            auto matIt = GetRegex("\\bmat\\d\\s+([a-zA-Z0-9_]+)(\\s*\\[.*?\\])?").globalMatch(code);
            while (matIt.hasNext())
            {
                QRegularExpressionMatch match = matIt.next();
                QString name = match.captured(1);
                if (!match.captured(2).isEmpty()) // Array
                    name += "[.*?]";
                if (varsDecl.contains(name))
                    name = "_vars." + name;
                matrices.append(name);
            }

            for (QString mat : matrices)
            {
                mat.replace("[", "\\[");
                mat.replace("]", "\\]");

                auto mulIt = GetRegex("((" + mat + ")|([a-zA-Z0-9]+\\((.*?, )?" + mat + "\\)))( *\\* *)(.*?);").globalMatch(code);
                while (mulIt.hasNext())
                {
                    QRegularExpressionMatch match = mulIt.next();
                    QString left = match.captured(1);
                    QString mul = match.captured(5);
                    QString right = match.captured(6);

                    // Truncate right by skipping trailing )
                    IntType len, parLevel = 0;
                    for (len = 0; len < right.length(); len++)
                    {
                        if (right.at(len) == '(')
                            parLevel++;
                        else if (right.at(len) == ')')
                            parLevel--;
                        if (parLevel < 0)
                            break;
                    }
                    right = right.left(len);

                    code = code.replace(left + mul + right, "mul(" + left + ", " + right + ")");
                }
            }

            // Find uniforms/matrices
            LoadCodeCommon(code);

            // Find user functions, send in attributes/varyings
            auto funcIt = GetRegex("^([a-zA-Z0-9]+?) ([a-zA-Z0-9]+?)\\(([^)]*)\\)\\n", QRegularExpression::MultilineOption).globalMatch(code);
            while (funcIt.hasNext())
            {
                QRegularExpressionMatch match = funcIt.next();
                QString typeName = match.captured(1);
                QString name = match.captured(2);
                QString args = match.captured(3);

                if (name == "main")
                    continue;

                if (isVertex)
                {
                    code.replace(match.captured(0), typeName + " " + name + " (Attrs _attrs, Vars _vars" + (args.isEmpty() ? "" : ", " + args) + ")\n");
                    code.replace(GetRegex("\\b" + name + "\\("), name + "(_attrs, _vars, ");
                }
                else
                {
                    code.replace(match.captured(0), typeName + " " + name + " (Vars _vars" + (args.isEmpty() ? "" : ", " + args) + ")\n");
                    code.replace(GetRegex("\\b" + name + "\\("), name + "(_vars, ");
                }

                code.replace(", )", ")");
                code.replace(typeName + " " + name + " (", typeName + " " + name + "(");
            }

            // Reuse the fixed type/function patterns across shaders and stages
            static const QPair<QRegularExpression, QString> replacements[] = {
                { QRegularExpression("\\bvec2\\("), "float2_(" },
                { QRegularExpression("\\bvec3\\("), "float3_(" },
                { QRegularExpression("\\bvec4\\("), "float4_(" },
                { QRegularExpression("\\bmat2\\("), "float2x2_(" },
                { QRegularExpression("\\bmat3\\("), "float3x3_(" },
                { QRegularExpression("\\bvec2\\b"), "float2" },
                { QRegularExpression("\\bvec3\\b"), "float3" },
                { QRegularExpression("\\bvec4\\b"), "float4" },
                { QRegularExpression("\\bmat2\\b"), "float2x2" },
                { QRegularExpression("\\bmat3\\b"), "float3x3" },
                { QRegularExpression("\\bmat4\\b"), "float4x4" },
                { QRegularExpression("\\bmix\\b"), "lerp" },
                { QRegularExpression("\\bfract\\b"), "frac" },
                { QRegularExpression("\\bpow\\b"), "power" },
                { QRegularExpression("\\batan\\b"), "atan2" },
                { QRegularExpression("\\bdFdx\\b"), "ddx" },
                { QRegularExpression("\\bdFdy\\b"), "ddy" },
            };
            for (const auto& replacement : replacements)
                code.replace(replacement.first, replacement.second);

            // Replace for with while
            code.replace(GetRegex("for \\((.*?); ?([a-zA-Z]+)(.*?); ?.*?\\)"), "\\1-1; [loop] while (++\\2\\3)");

            return code;
        };

        vsCode = processCode(vsCode, true);
        fsCode = processCode(fsCode, false);

        // Generate CBuffers and sampler declarations
        QString staticBufferDecl = "{\n";
        QString bufferDecl = "{\n\tstruct {\n";
        QString samplersDecl = "";
        for (IntType i = 0, s = 0; i < numUniforms; i++)
        {
            const UniformState& uni = uniforms[i];
            if (uni.type == Shader::SAMPLER2D)
            {
                samplersDecl += "Texture2D " + uni.name + " : register(t" + NumStr(s) + ");\n";
                samplersDecl += "SamplerState " + uni.name + "_s : register(s" + NumStr(s) + ");\n";
                s++;
            }
            else
            {
                QString decl = "\t" + dataTypeD3D11Map.value(uni.type) + " " + uni.name;
                if (uni.isArray)
                    decl += "[" + NumStr(uni.arrayMaxSize) + "]";
                decl += ";\n";

                if (uni.isStatic)
                    staticBufferDecl += decl;
                else
                {
                    bufferDecl += "\t" + decl;
                    QRegularExpression uniFind = GetRegex("\\b" + uni.name + "\\b");
                    QString uniRepl = "_obj[_vars._vObjIndex]." + uni.name;
                    vsCode.replace(uniFind, uniRepl);
                    fsCode.replace(uniFind, uniRepl);
                }
            }
        }

        // Add UvRect & TexRepeat uniform
        if (numSamplers > 0)
        {
            AddUniform("_uUvRect", "vec4", true, true, numSamplers);
            AddUniform("_uTexRepeat", "int", true, true, numSamplers);
            staticBufferDecl += "\tfloat4 _uUvRect[" + NumStr(numSamplers) + "];\n";
            staticBufferDecl += "\tint _uTexRepeat[" + NumStr(numSamplers) + "];\n";
        }

        // Finalize buffer declarations
        IntType bufId = 0;
        if (staticBufferSize)
            staticBufferDecl = "cbuffer StaticBuffer : register(b" + NumStr(bufId++) + ")\n" + staticBufferDecl + "}\n\n";
        else
            staticBufferDecl = "";

        if (useBatching)
        {
            // Get maximum objects allowed
            batchBufferObjectSize = ceil(batchBufferObjectSize / 16.0) * 16;
            batchBufferMaxObjects = D3D11_MAX_BATCH_BUFFER_SIZE / batchBufferObjectSize;

            bufferDecl = "cbuffer ObjectBuffer : register(b" + NumStr(bufId++) + ")\n" + bufferDecl + "\t} _obj[" + NumStr(batchBufferMaxObjects) + "];\n}\n";
        }
        else
            bufferDecl = "";

        if (!samplersDecl.isEmpty())
            samplersDecl += "\n";

        // Functions
        QString funcsDecl = "float mod(float a, float b) { return a - b * floor(a / b); }\n";
        funcsDecl += "float2 mod(float2 a, float2 b) { return float2(mod(a.x, b.x), mod(a.y, b.y)); }\n";
        funcsDecl += "float power(float x, float y) { return pow(abs(x), y); };\n";
        funcsDecl += "float3 power(float3 x, float3 y) { return pow(abs(x), y); };\n";
        funcsDecl += "float2 float2_(float x) { return float2(x, x); };\n";
        funcsDecl += "float2 float2_(float x, float y) { return float2(x, y); };\n";
        funcsDecl += "float2 float2_(float2 x) { return x; };\n";
        funcsDecl += "float3 float3_(float x) { return float3(x, x, x); };\n";
        funcsDecl += "float3 float3_(float x, float y, float z) { return float3(x, y, z); };\n";
        funcsDecl += "float3 float3_(float2 x, float y) { return float3(x.x, x.y, y); };\n";
        funcsDecl += "float3 float3_(float3 x) { return x; };\n";
        funcsDecl += "float4 float4_(float x) { return float4(x, x, x, x); };\n";
        funcsDecl += "float4 float4_(float3 x, float y) { return float4(x, y); };\n";
        funcsDecl += "float4 float4_(float x, float3 y) { return float4(x, y); };\n";
        funcsDecl += "float4 float4_(float2 x, float2 y) { return float4(x, y); };\n";
        funcsDecl += "float4 float4_(float2 x, float y, float z) { return float4(x.x, x.y, y, z); };\n";
        funcsDecl += "float4 float4_(float x, float y, float z, float w) { return float4(x, y, z, w); };\n";
        funcsDecl += "float4 float4_(float4 x) { return x; };\n";
        funcsDecl += "float2x2 float2x2_(float x) { return float2x2(x, 0.0, 0.0, x); };\n";
        funcsDecl += "float2x2 float2x2_(float2 x, float2 y) { return transpose(float2x2(x, y)); };\n";
        funcsDecl += "float2x2 float2x2_(float x, float y, float z, float w) { return transpose(float2x2(x, y, z, w)); };\n";
        funcsDecl += "float2x2 float2x2_(float2x2 x) { return x; };\n";
        funcsDecl += "float3x3 float3x3_(float3 x, float3 y, float3 z) { return transpose(float3x3(x, y, z)); };\n";
        funcsDecl += "float3x3 float3x3_(float x, float y, float z, float w, float v, float u, float t, float s, float r) { return transpose(float3x3(x, y, z, w, v, u, t, s, r)); };\n";
        funcsDecl += "float3x3 float3x3_(float3x3 x) { return x; };\n";

        vsCode = staticBufferDecl + bufferDecl + samplersDecl + funcsDecl + vsCode;
        fsCode = staticBufferDecl + bufferDecl + samplersDecl + funcsDecl + fsCode;

        Heap<char> vsData, fsData;
        QString vsCacheName, fsCacheName;
    #if !RELEASE_MODE
        vsCacheName = ASSETS_DIR"/Shaders/Compiled/" + name + ".vsh.d3d";
        fsCacheName = ASSETS_DIR"/Shaders/Compiled/" + name + ".fsh.d3d";

        if (useCache && QFile::exists(vsCacheName) && QFile::exists(fsCacheName))
        {
            QDateTime cacheModified = std::min(QFileInfo(vsCacheName).lastModified(), QFileInfo(fsCacheName).lastModified());
            if (QFileInfo(__FILE__).lastModified() >= cacheModified ||
                QFileInfo(QFileInfo(__FILE__).absolutePath() + "/Shader.cpp").lastModified() >= cacheModified)
                useCache = false;

            for (const QString& sourceName : sourceDependencies)
            {
                if (QFileInfo(sourceName).lastModified() >= cacheModified)
                {
                    useCache = false;
                    break;
                }
            }
        }
    #else
        vsCacheName = ":/Shaders/Compiled/" + name + ".vsh.d3d";
        fsCacheName = ":/Shaders/Compiled/" + name + ".fsh.d3d";
    #endif

        if (!useCache || !QFile::exists(vsCacheName) || !QFile::exists(fsCacheName))
        {
        #if !RELEASE_MODE
            if (!CompileCodeD3D11(vsCode, "vs_4_0", vsCacheName, vsData) ||
                !CompileCodeD3D11(fsCode, "ps_4_0", fsCacheName, fsData))
                return;
        #else
            WARNING("No cache found for shader: " + name);
            return;
        #endif
        }
        else
        {
            QFile vsFile(vsCacheName), fsFile(fsCacheName);
            if (!vsFile.open(QFile::ReadOnly) || !fsFile.open(QFile::ReadOnly))
            {
                WARNING("Could not open shader cache for " + name);
                return;
            }
            vsData = vsFile.readAll();
            fsData = fsFile.readAll();
        }
        D3DCheckError(D3DDevice->CreateVertexShader(vsData.Data(), vsData.Size(), nullptr, &d3dVertexShader));
        D3DCheckError(D3DDevice->CreatePixelShader(fsData.Data(), fsData.Size(), nullptr, &d3dPixelShader));

        QString gsCode = LoadPointD3D11(varsDecl, useCache);

    #if !RELEASE_MODE
        SaveConvertedCode(vsCode, fsCode, "hlsl", gsCode);
    #endif

        // Create layout if needed
        if (!d3dInputLayout[vertexFormat])
        {
            QVector<D3D11_INPUT_ELEMENT_DESC> elements;
            IntType offset = 0;
            auto addElement = [&](DXGI_FORMAT format, IntType size)
            {
                char* name = new char[2]{ (char)((int)'A' + elements.size()), '\0'};
                elements.append({ name, 0, format, 0, (UINT)offset, D3D11_INPUT_PER_VERTEX_DATA, 0});
                offset += size;
            };

            switch (vertexFormat)
            {
                case PRIMITIVE:
                {
                    addElement(DXGI_FORMAT_R32G32B32_FLOAT, sizeof(float) * 3);
                    addElement(DXGI_FORMAT_R32G32B32A32_FLOAT, sizeof(float) * 4);
                    addElement(DXGI_FORMAT_R32G32_FLOAT, sizeof(float) * 2);
                    break;
                }

                case VERTEX_BUFFER:
                {
                    addElement(DXGI_FORMAT_R32G32B32_FLOAT, sizeof(float) * 3);
                    addElement(DXGI_FORMAT_R32G32_FLOAT, sizeof(float) * 2);
                    addElement(DXGI_FORMAT_R32_UINT, sizeof(uint32_t));
                    addElement(DXGI_FORMAT_R32_UINT, sizeof(uint32_t));
                    addElement(DXGI_FORMAT_R32_UINT, sizeof(uint32_t));
                    for (int i = 0; i < 4; i++)
                    {
                        QByteArray name = QString((char)('F' + i)).toLocal8Bit();
                        D3D11_INPUT_ELEMENT_DESC el = {};
                        el.SemanticName = new char[2]{ name[0], 0 };
                        el.Format = DXGI_FORMAT_R32G32B32A32_FLOAT;
                        el.InputSlot = 1;
                        el.AlignedByteOffset = i * 4 * sizeof(float);
                        el.InputSlotClass = D3D11_INPUT_PER_VERTEX_DATA;
                        elements.append(el);
                    }
                    break;
                }

                case WORLD:
                {
                    addElement(DXGI_FORMAT_R32_UINT, sizeof(uint32_t));
                    addElement(DXGI_FORMAT_R32_UINT, sizeof(uint32_t));
                    break;
                }
            }

            D3DCheckError(D3DDevice->CreateInputLayout(elements.data(), elements.size(), vsData.Data(), vsData.Size(), &d3dInputLayout[vertexFormat]));
            for (D3D11_INPUT_ELEMENT_DESC& el : elements)
                delete[] el.SemanticName;
        }

        // Create constant buffers
        D3D11_BUFFER_DESC cBufferDesc = {};
        cBufferDesc.BindFlags = D3D11_BIND_CONSTANT_BUFFER;
        cBufferDesc.CPUAccessFlags = 0;
        cBufferDesc.Usage = D3D11_USAGE_DEFAULT;

        if (useBatching)
        {
            batchBufferSize = ceil((batchBufferMaxObjects * batchBufferObjectSize) / 16.0) * 16;
            batchBufferData = new char[batchBufferSize];
            cBufferDesc.ByteWidth = batchBufferSize;
            cBufferDesc.CPUAccessFlags = D3D11_CPU_ACCESS_WRITE;
            cBufferDesc.Usage = D3D11_USAGE_DYNAMIC;
            D3DCheckError(D3DDevice->CreateBuffer(&cBufferDesc, nullptr, &d3dObjectBuffer));
        }

        if (staticBufferSize)
        {
            staticBufferSize = ceil(staticBufferSize / 16.0) * 16;
            staticBufferData = new char[staticBufferSize];
            cBufferDesc.ByteWidth = staticBufferSize;
            cBufferDesc.CPUAccessFlags = 0;
            cBufferDesc.Usage = D3D11_USAGE_DEFAULT;
            D3DCheckError(D3DDevice->CreateBuffer(&cBufferDesc, nullptr, &d3dStaticBuffer));
        }

        if (numSamplers)
        {
            samplerRepeatDataSize = (numSamplers - 1) * 4 + 1;
            samplerRepeatData = new int32_t[samplerRepeatDataSize];
        }
	}

#if !RELEASE_MODE
	BoolType Shader::CompileCodeD3D11(const QString& code, const QString& target, const QString& cacheName, Heap<char>& dst)
	{
        ID3DBlob* data = nullptr;
        ID3DBlob* errMsgs = nullptr;
        DWORD flags = D3DCOMPILE_PACK_MATRIX_COLUMN_MAJOR | D3DCOMPILE_ENABLE_STRICTNESS;
    #if 0
        flags |= D3DCOMPILE_DEBUG;
    #else
        flags |= D3DCOMPILE_OPTIMIZATION_LEVEL3;
    #endif

        std::string codeStd = code.toStdString();
        std::string targetStd = target.toStdString();

        DEBUG("Compiling " + name + " (" + target + ")");
        if (FAILED(D3DCompile(codeStd.c_str(), code.length(), nullptr, nullptr, nullptr, "main", targetStd.c_str(), flags, 0, &data, &errMsgs)))
        {
            QString errMsg = errMsgs ? QString::fromUtf8((const char*)errMsgs->GetBufferPointer(), errMsgs->GetBufferSize()) : "No compiler diagnostics";
            WARNING("Compiling " + name + " (" + target + ") shader failed\n\t" + errMsg);
            DEBUG(code);

            releaseAndReset(errMsgs);
            releaseAndReset(data);

            return false;
        }
        releaseAndReset(errMsgs);

        // Write to output heap
        dst.Alloc(data->GetBufferSize());
        memcpy(dst.data, data->GetBufferPointer(), data->GetBufferSize());
        data->Release();

        // Write to file
        QFile file(cacheName);
        AddPerms(file);
        if (!file.open(QFile::WriteOnly))
        {
            WARNING("Could not open file: " + file.errorString());
            return false;
        }
        file.write(dst.Data(), dst.Size());

        return true;
	}
#endif
}
#endif
