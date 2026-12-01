#undef __glext_h_
#include <qopenglext.h>

#include "Shader.hpp"
#include "Render/GraphicsApiHandler.hpp"
#include "Render/Vertex.hpp"

namespace CppProject
{
	void Shader::LoadCodeOpenGL(QString vsCode, QString fsCode, BoolType useCache)
	{
		// Batching requires SSBO (GL 4.3+ only)
		if (!gl43Supported)
			useBatching = false;

		// Free program and SSBO
		deleteAndReset(program);

		if (glSsboId)
			GFX->glDeleteBuffers(1, &glSsboId);

		glSsboId = 0;

		// Clear multi-view data
		glPointEye = glPointProjection = glPointVertical = -1;

		// Convert from GLES to GLSL for a given shader
		auto processCode = [&](QString code, BoolType isVertex)
		{
			QString header = "";

			// Move preprocessor declarations to header
			const QStringList preprocessorExceptions = { "#if", "#endif", "#ifndef", "#ifdef" };
			for (QString line : code.split("\n"))
			{
				QString declaration = line.section(" ", 0, 0);

				if (line.startsWith("#") && !preprocessorExceptions.contains(declaration))
				{
					header += line + "\n";
					code.replace(line + "\n", "");
				}
			}

			if (!isVertex)
			{
				// Single rendertarget
				if (code.contains("gl_FragColor"))
				{
					header += "layout(location = 0) out vec4 out_FragColor;\n";
					code.replace("gl_FragColor", "out_FragColor");

					numOutputs = 1;
				}
				else // Multiple rendertargets
				{
					while (true)
					{
						QString outNumStr = NumStr(numOutputs);
						QString outData = "gl_FragData[" + outNumStr + "]";
						if (!code.contains(outData))
							break;

						header += "layout(location = " + outNumStr + ") out vec4 out_FragData" + outNumStr + ";\n";
						code.replace(outData, "out_FragData" + outNumStr);

						numOutputs++;
					}
				}
			}

			// Texture2D function to sample using UvRect uniform
			if (code.contains("texture2D("))
			{
				header += "\n"
					"vec4 _sampleUvRect(sampler2D s, vec4 uvRect, int repeatMode, vec2 uv)\n"
					"{\n"
					"\tvec2 lodUv = uvRect.xy + uv * uvRect.zw;\n"
					"\tlodUv.y = 1.0 - lodUv.y;\n"
					"\tvec2 derivX = dFdx(lodUv);\n"
					"\tvec2 derivY = dFdy(lodUv);\n"
					"\tif (repeatMode > 0) uv = mod(uv, vec2(1.0, 1.0));\n"
					"\tuv = uvRect.xy + uv * uvRect.zw;\n"
					"\tuv.y = 1.0 - uv.y;\n"
					"\tvec4 color = textureGrad(s, uv, derivX, derivY);\n"
					"\tif (repeatMode >= 2)\n"
					"\t{\n"
					"\t\tvec2 size = vec2(textureSize(s, 0));\n"
					"\t\tvec2 dx = derivX * size, dy = derivY * size;\n"
					"\t\tif (repeatMode == 3 || max(dot(dx, dx), dot(dy, dy)) <= 1.0)\n"
					"\t\t{\n"
					"\t\t\t// The sampler clamps to the gutter; blend with the opposite edge instead\n"
					"\t\t\tvec2 origin = vec2(uvRect.x, 1.0 - uvRect.y - uvRect.w);\n"
					"\t\t\tvec2 lo = origin + 0.5 / size;\n"
					"\t\t\tvec2 hi = max(lo, origin + uvRect.zw - 0.5 / size);\n"
					"\t\t\tvec2 inner = clamp(uv, lo, hi);\n"
					"\t\t\tvec2 weight = abs(uv - inner) * size;\n"
					"\t\t\tvec2 other = mix(hi, lo, step(inner, uv));\n"
					"\t\t\tif (weight.x > 0.0)\n"
					"\t\t\t\tcolor = mix(color, textureGrad(s, vec2(other.x, inner.y), derivX, derivY), weight.x);\n"
					"\t\t\tif (weight.y > 0.0)\n"
					"\t\t\t{\n"
					"\t\t\t\tvec4 row = textureGrad(s, vec2(inner.x, other.y), derivX, derivY);\n"
					"\t\t\t\tif (weight.x > 0.0)\n"
					"\t\t\t\t\trow = mix(row, textureGrad(s, other, derivX, derivY), weight.x);\n"
					"\t\t\t\tcolor = mix(color, row, weight.y);\n"
					"\t\t\t}\n"
					"\t\t}\n"
					"\t}\n"
					"\treturn color;\n"
					"}\n\n"
                    "// Optimized depth lookup\n"
					"vec4 _sampleDepth(sampler2D s, bool repeat, vec2 uv)\n"
					"{\n"
					"\tvec2 lodUv = vec2(uv.x, 1.0 - uv.y);\n"
					"\tvec2 derivX = dFdx(lodUv);\n"
					"\tvec2 derivY = dFdy(lodUv);\n"
					"\tif (repeat) uv = mod(uv, vec2(1.0, 1.0));\n"
					"\tuv.y = 1.0 - uv.y;\n"
					"\treturn textureGrad(s, uv, derivX, derivY);\n"
					"}\n\n";
			}

			// New keywords
			code.replace("attribute", "in");
			code.replace("varying", isVertex ? "out" : "in");

			// Convert attributes (vertex)
			if (isVertex && vertexFormat == VERTEX_BUFFER)
			{
				if (code.contains("void applyBend("))
				{
					code.replace("in vec3 in_Position;", "in vec3 _aPosition;\nvec3 in_Position;");
					header += "in vec4 _aBend0;\nin vec4 _aBend1;\nin vec4 _aBend2;\nin vec4 _aBend3;\n";
					code.replace(QRegularExpression("void main\\(\\)\\s*\\{"), "void main()\n{\n\tin_Position = _aPosition;\n\tapplyBend(in_Position, in_Normal, in_Tangent, in_Custom, _aBend0, _aBend1, _aBend2, _aBend3);\n");
				}

				code.replace("in vec3 in_Normal;\n", "");
				code.replace("in vec4 in_Custom;\n", "");
				code.replace("in vec3 in_Tangent;\n", "");

				header += "in uint _aData1;\n"
					"in uint _aData2;\n"
					"in uint _aTangent;\n"
					"vec3 in_Normal = " UNPACK_VERTEX_NORMAL("_aData1") ";\n"
					"vec4 in_Custom = " UNPACK_VERTEX_CUSTOM("_aData2", "_aData1") ";\n"
					"vec3 in_Tangent = " UNPACK_VERTEX_NORMAL("_aTangent") ";\n";
			}

			if (useBatching)
			{
				// Add index attribute & variant
				if (isVertex)
				{
					code.replace("gl_Position = ", "_vObjIndex = _objIndex;\n\tgl_Position = ");
					header += "flat out uint _vObjIndex;\nuint _objIndex = (_aData2 >> 16) + uint(gl_InstanceID);\n";
				}
				else
					header += "flat in uint _vObjIndex;\n";
			}

			// Header with nice separation
			if (header != "")
				code = header + "\n/// ----------------------------------- ///\n\n" + code;

			// Load uniforms/matrices
			LoadCodeCommon(code);

			return code;
		};

		// Process Vertex & Fragment code
		vsCode = processCode(vsCode, true);
		fsCode = processCode(fsCode, false);

		// Generate SSBO buffer statement
		if (useBatching)
		{
			// Get maximum objects allowed
			batchBufferObjectSize = ceil(batchBufferObjectSize / 16.0) * 16;
			batchBufferMaxObjects = OPENGL_MAX_BATCH_BUFFER_SIZE / batchBufferObjectSize;
			batchBufferSize = batchBufferMaxObjects * batchBufferObjectSize;

			// Add SSBO for uniform data
			QString ssboDef = "layout(std430, binding = 2) buffer _ssbo\n{\n";
			ssboDef += "\tstruct\n\t{\n";
			for (IntType i = 0; i < numUniforms; i++)
			{
				UniformState& uni = uniforms[i];
				if (uni.isStatic)
					continue;

				ssboDef += "\t\t" + uni.typeName + " " + uni.name + ";\n";

				// Remove uniform from header and add array accesor with vertex index
				QRegularExpression uniHeader = GetRegex("uniform " + uni.typeName + " " + uni.name + ";(.*?)\n");
				QRegularExpression uniFind = GetRegex("\\b" + uni.name + "\\b");
				QString uniReplVs = "_obj[_objIndex]." + uni.name;
				QString uniReplFs = "_obj[_vObjIndex]." + uni.name;

				vsCode = vsCode.replace(uniHeader, "");
				fsCode = fsCode.replace(uniHeader, "");
				vsCode = vsCode.replace(uniFind, uniReplVs);
				fsCode = fsCode.replace(uniFind, uniReplFs);
			}

			ssboDef += "\t} _obj[" + NumStr(batchBufferMaxObjects) + "];\n};\n\n";
			vsCode = ssboDef + vsCode;
			fsCode = ssboDef + fsCode;
		}

		// Add defines
		QString defines = "#version " + glslVersion + "\n";
		defines += "#extension GL_ARB_explicit_attrib_location : enable\n";

		// Add UvRect & TexRepeat uniform
		if (numSamplers > 0)
		{
			AddUniform("_uUvRect", "vec4", true, true, numSamplers);
			AddUniform("_uTexRepeat", "int", true, true, numSamplers);

			defines += "uniform vec4[" + NumStr(numSamplers) + "] _uUvRect;\n";
			defines += "uniform int[" + NumStr(numSamplers) + "] _uTexRepeat;\n";
		}

		// Compile
		vsCode = defines + vsCode;
		fsCode = defines + fsCode;

		if (!LoadPointOpenGL(vsCode, fsCode))
		{
			if (!LoadProgramOpenGL(vsCode, fsCode))
				return;

		#if !RELEASE_MODE
			SaveConvertedCode(vsCode, fsCode, "glsl");
		#endif
		}

		// Find uniform locations
		for (IntType i = 0; i < numUniforms; i++)
			if (uniforms[i].isStatic)
				uniforms[i].glLocation = program->uniformLocation(uniforms[i].name);

		for (StringType name : samplerNameMap.keys())
			samplerState[samplerNameMap[name]].glLocation = uniforms[uniformNameMap[name]].glLocation;

		for (IntType m = 0; m < 6; m++)
		{
			QString name = matrixUniformName[m];
			if (matrixState[m].active)
				matrixState[m].uniform.glLocation = uniforms[uniformNameMap[name]].glLocation;
		}

		// Store attribute locations
		switch (vertexFormat)
		{
			case PRIMITIVE:
			{
				attributeLocation[0] = program->attributeLocation("in_Position");
				attributeLocation[1] = program->attributeLocation("in_Colour");
				attributeLocation[2] = program->attributeLocation("in_TextureCoord");
				break;
			}

			case VERTEX_BUFFER:
			{
				attributeLocation[0] = program->attributeLocation("in_Position");
				if (attributeLocation[0] < 0)
					attributeLocation[0] = program->attributeLocation("_aPosition");
				
				attributeLocation[1] = program->attributeLocation("in_TextureCoord");
				attributeLocation[2] = program->attributeLocation("_aData1");
				attributeLocation[3] = program->attributeLocation("_aData2");
				attributeLocation[4] = program->attributeLocation("_aTangent");

				for (int i = 0; i < 4; i++)
					attributeLocation[5 + i] = program->attributeLocation("_aBend" + NumStr(i));
				
				break;
			}

			case WORLD:
			{
				attributeLocation[0] = program->attributeLocation("in_Pos");
				attributeLocation[1] = program->attributeLocation("in_Data");
				break;
			}

			default:
				WARNING("Unknown vertex format");
		}

		// Create buffers for batching
		if (useBatching)
		{
			// Create batch buffer
			batchBufferData = new char[batchBufferSize];

			// Create SSBO and initialize
			GFX->glGenBuffers(1, &glSsboId);
			GFX->glBindBuffer(GL_SHADER_STORAGE_BUFFER, glSsboId);
			GFX->glBufferData(GL_SHADER_STORAGE_BUFFER, batchBufferSize, batchBufferData, GL_DYNAMIC_COPY);
			GFX->glBindBuffer(GL_SHADER_STORAGE_BUFFER, 0);
			GL_CHECK_ERROR();

			// Get block index
			glSsboBlockIndex = gl43Core->glGetProgramResourceIndex(program->programId(), GL_SHADER_STORAGE_BLOCK, "_ssbo");
		}

		program->release();
	}

	BoolType Shader::LoadProgramOpenGL(const QString& vsCode, const QString& fsCode, const QString& gsCode)
	{
		program = new QOpenGLShaderProgram;

		if (!program->addShaderFromSourceCode(QOpenGLShader::Vertex, vsCode) ||
			!program->addShaderFromSourceCode(QOpenGLShader::Fragment, fsCode) ||
			(!gsCode.isEmpty() && !program->addShaderFromSourceCode(QOpenGLShader::Geometry, gsCode)) ||
			!program->bind())
		{
			WARNING("Loading " + name + " shader failed\n\t" + program->log());
			deleteAndReset(program);

			return false;
		}

		return true;
	}
}
