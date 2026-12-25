#include "Generated/GmlFunc.hpp"
#include "Generated/Scripts.hpp"

#include "AppHandler.hpp"
#include "Render/GraphicsApiHandler.hpp"
#include "Render/PrimitiveRenderer.hpp"

namespace CppProject
{
	BoolType clip_is_active()
	{
		return GFX->clipEnabled;
	}

	void clip_begin(IntType x, IntType y, IntType width, IntType height)
	{
		if (width == 0 && height == 0) // Re-use previous rect
			GFX->ClipBegin(GFX->clipRect);
		else
			GFX->ClipBegin({ (int)x, (int)y, (int)width, (int)height });
	}

	void clip_end()
	{
		GFX->ClipEnd();
	}

	void draw_line_smooth(ArrType points, RealType w, IntType color, RealType alpha, BoolType rounded)
	{
		struct Point { RealType x, y; };
		QVector<Point> path, dirs;
		alpha = std::clamp(alpha * draw_get_alpha(), 0.0, 1.0);

		// Fade out over a pixel along the edges
		const RealType offsets[4] = { -w / 2.0 - 0.5, -w / 2.0 + 0.5, w / 2.0 - 0.5, w / 2.0 + 0.5 };
		const RealType alphas[4] = { 0.0, alpha, alpha, 0.0 };

		// Get segment directions, skipping points at the same position
		for (IntType i = 0; i < points.Size(); i++)
		{
			VecType vec = points.Value(i);
			Point point = { vec.x, vec.y };
			if (!path.isEmpty())
			{
				RealType dx = point.x - path.last().x;
				RealType dy = point.y - path.last().y;
				RealType len = std::sqrt(dx * dx + dy * dy);
				if (len == 0.0)
					continue;

				dirs.append({ dx / len, dy / len });
			}

			path.append(point);
		}

		const int amount = dirs.size();
		const bool closed = (amount > 2 && std::hypot(path.last().x - path.first().x, path.last().y - path.first().y) < 0.001);

		PR->Begin(pr_trianglelist, -1);

		for (int i = 0; i < amount; i++)
		{
			// Get position and normal of the segment's start and end
			Point pos[2], normal[2];
			const Point& dir = dirs[i];
			for (int e = 0; e < 2; e++)
			{
				pos[e] = path[i + e];
				normal[e] = { -dir.y, dir.x };

				int joined = (e == 0 ? i - 1 : i + 1);
				if (closed)
					joined = (joined + amount) % amount;
				else if (joined < 0 || joined >= amount)
				{
					RealType outward = (e == 0 ? -1.0 : 1.0);
					if (rounded)
					{
						// Add a half circle past the end
						const int detail = std::max(4, (int)std::ceil(w * 2.0));
						const RealType radIn = std::max(0.0, w / 2.0 - 0.5);
						const RealType radOut = w / 2.0 + 0.5;
						Point dir1 = normal[e];

						auto addArc = [&](const Point& arcDir, RealType radius, RealType vertexAlpha)
						{
							PR->Add({ { pos[e].x + arcDir.x * radius, pos[e].y + arcDir.y * radius }, { 0.0, 0.0 }, color, vertexAlpha });
						};

						for (int s = 1; s <= detail; s++)
						{
							RealType angle = M_PI * s / detail;
							Point dir2 = {
								normal[e].x * std::cos(angle) + dir.x * std::sin(angle) * outward,
								normal[e].y * std::cos(angle) + dir.y * std::sin(angle) * outward
							};

							addArc(dir1, 0.0, alpha); addArc(dir1, radIn, alpha); addArc(dir2, radIn, alpha);
							addArc(dir1, radIn, alpha); addArc(dir1, radOut, 0.0); addArc(dir2, radOut, 0.0);
							addArc(dir1, radIn, alpha); addArc(dir2, radOut, 0.0); addArc(dir2, radIn, alpha);
							dir1 = dir2;
						}
						continue;
					}

					// Fade out over a pixel past the end
					RealType len = std::hypot(path[i + 1].x - path[i].x, path[i + 1].y - path[i].y);
					pos[e].x -= dir.x * outward * std::min(0.5, len / 2.0);
					pos[e].y -= dir.y * outward * std::min(0.5, len / 2.0);

					auto addCap = [&](int o, bool faded)
					{
						RealType x = pos[e].x + normal[e].x * offsets[o] + (faded ? dir.x * outward : 0.0);
						RealType y = pos[e].y + normal[e].y * offsets[o] + (faded ? dir.y * outward : 0.0);
						PR->Add({ { x, y }, { 0.0, 0.0 }, color, faded ? 0.0 : alphas[o] });
					};

					for (int o = 0; o < 3; o++)
					{
						addCap(o, false); addCap(o + 1, false); addCap(o + 1, true);
						addCap(o, false); addCap(o + 1, true); addCap(o, true);
					}
					continue;
				}

				const Point& other = dirs[joined];
				RealType turn = dir.x * other.x + dir.y * other.y;
				if (turn > -0.5) // Share the edge with the next segment to avoid gaps and overlaps
					normal[e] = { -(dir.y + other.y) / (1.0 + turn), (dir.x + other.x) / (1.0 + turn) };
				else // Extend sharp corners to fill the gap
				{
					RealType extend = (e == 0 ? -w / 2.0 : w / 2.0);
					pos[e].x += dir.x * extend;
					pos[e].y += dir.y * extend;
				}
			}

			auto add = [&](int e, int o)
			{
				PR->Add({ { pos[e].x + normal[e].x * offsets[o], pos[e].y + normal[e].y * offsets[o] }, { 0.0, 0.0 }, color, alphas[o] });
			};

			for (int o = 0; o < 3; o++)
			{
				add(0, o); add(1, o); add(1, o + 1);
				add(0, o); add(1, o + 1); add(0, o + 1);
			}
		}
	}

	void draw_vertex_color_subpixel(RealType x, RealType y, IntType color, RealType alpha)
	{
		PR->Add({ { x, y }, { 0.0, 0.0 }, color, std::clamp(alpha, 0.0, 1.0) });
	}
}
