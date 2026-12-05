#include "Sprite.hpp"

#include "Render/Texture.hpp"
#include "Render/TexturePage.hpp"
#include "Shader.hpp"
#include "Surface.hpp"

#include <QtGui/private/qpnghandler_p.h>

namespace CppProject
{
	QVector<Sprite*> Sprite::allSprites;

	static QImage LoadImage(const QString& filename)
	{
		QFile file(filename);
		if (!file.open(QIODevice::ReadOnly))
			return QImage();

		// Decode PNGs directly without image plugin discovery
		if (QPngHandler::canRead(&file))
		{
			QPngHandler reader;
			reader.setDevice(&file);

			QImage image;
			if (reader.read(&image))
				return image;

			return QImage();
		}

		// Keep format detection for other supported image types
		file.close();
		return QImage(filename);
	}

	Sprite::Sprite(Sprite* other) : Asset(ID_Sprite)
	{
		allSprites.append(this);
		size = other->size;
		origin = other->origin;
		
		for (Frame* frame : other->frames)
		{
			QImage copy;
			if (frame->pageLoc)
			{
				if (frame->pageLoc->page)
					copy = frame->pageLoc->page->image.copy(frame->pageLoc->rect);
			}
			else
				copy = frame->image.copy();

			
			frames.append(new Frame(copy, false));
		}
	}

	Sprite::Sprite(QString name, IntType subAssetId, int numFrames, QPoint origin) : Asset(ID_Sprite, subAssetId, name)
	{
		allSprites.append(this);
		this->origin = origin;

		const QString prefix = ":/Sprites/" + name + "_frame_";
		frames.reserve(numFrames);
		for (int f = 0; f < numFrames; f++)
		{
			QImage image = LoadImage(prefix + QString::number(f) + ".png");
			image.convertTo(QImage::Format_RGBA8888);

			size = image.size();
			frames.append(new Frame(image, true));
		}
	}

	Sprite::Sprite(QImage image, QPoint origin) : Asset(ID_Sprite)
	{
		allSprites.append(this);
		this->origin = origin;

		image.convertTo(QImage::Format_RGBA8888);
		size = image.size();
		frames.append(new Frame(image, false));
	}

	Sprite::Sprite(const StringType& filename, QPoint origin) : Asset(ID_Sprite)
	{
		allSprites.append(this);
		this->origin = origin;

		QImage image = LoadImage(filename);
		image.convertTo(QImage::Format_RGBA8888);
		size = image.size();
		frames.append(new Frame(image, false));
	}

	Sprite::Sprite(Surface* surface, QPoint origin) : Asset(ID_Sprite)
	{
		allSprites.append(this);
		useTexturePage = (TexturePage::currentPageIndex > 1);
		this->origin = origin;
		size = surface->size;

		frames.append(new Frame(surface->ToImage(), false));
	}
	
	Sprite::Sprite(Surface* surface, QRect rect, QPoint origin) : Asset(ID_Sprite)
	{
		allSprites.append(this);
		useTexturePage = (TexturePage::currentPageIndex > 1);
		this->origin = origin;
		size = surface->size;

		frames.append(new Frame(surface->ToImage().copy(rect), false));
	}

	Sprite::~Sprite()
	{
		allSprites.removeOne(this);

		for (Frame* frame : frames)
			delete frame;
	}

	IntType Sprite::GetTexture(IntType index)
	{
		if (index >= frames.size())
			return -1;

		if (index < 0)
			index = 0;

		return frames[index]->GetTexture();
	}

	QColor Sprite::GetPixel(IntType index, QPoint point) const
	{
		if (index < 0 || index >= frames.size())
			return Qt::transparent;

		Frame* frame = frames[index];
		if (frame->pageLoc) // Pixel from texture page
		{
			if (frame->pageLoc->page)
				return frame->pageLoc->page->image.pixelColor(frame->pageLoc->rect.topLeft() + point);
			else
				return Qt::transparent;
		}
		else // Pixel from image
			return frame->image.pixelColor(point);
	}

	Sprite::Frame::Frame(QImage image, bool toPage) : image(image)
	{
		texturePageIndex = TexturePage::currentPageIndex;
		if (toPage)
		{
			// Check if image is supported for a texture page
			if (pageLoc = TexturePage::Add(image, texturePageIndex))
				this->image = QImage();
		}
	}

	Sprite::Frame::~Frame()
	{
		deleteAndReset(texture);
		deleteAndReset(pageLoc);
	}

	IntType Sprite::Frame::GetTexture()
	{
		// Get texture page location ID or texture ID from QImage
		if (pageLoc)
			return pageLoc->id;

		if (!texture)
		{
			if (image.isNull())
				return -1;

			texture = new Texture(image);
		}

		const IntType id = texture->GetId();
		if (id > 0 && freeCpuData && !image.isNull())
			image = QImage();

		return id;
	}

	bool Sprite::Frame::MoveToTexturePage()
	{
		if (pageLoc) // Already on texture page
			return false;

		if (pageLoc = TexturePage::Add(image, texturePageIndex))
		{
			deleteAndReset(texture);
			image = QImage(); // Free image
		}

		return (pageLoc != nullptr);
	}
}
