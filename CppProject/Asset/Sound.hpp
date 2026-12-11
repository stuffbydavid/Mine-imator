#pragma once
#include "Asset.hpp"
#include "Type/ArrType.hpp"

#include <AL/alext.h>
#include <atomic>
#include <memory>
#include <QByteArray>
#include <QVector>

namespace CppProject
{
	class AudioHandler
	{
	public:
		AudioHandler() = default;
		~AudioHandler();

		// Connect to the default output and register device notifications.
		void Init();

		// Check the connection and follow default output changes.
		void Update();

		BoolType supported = false;

	private:
		// Flag playback device changes for the main thread.
		static void ALC_APIENTRY DeviceEvent(ALCenum, ALCenum deviceType, ALCdevice*, ALCsizei, const ALCchar*, void* userParam) noexcept;

		ALCdevice* device = nullptr;
		ALCcontext* context = nullptr;
		QString deviceName;
		QString defaultDeviceName;
		std::chrono::steady_clock::time_point checkTime;
		std::atomic<BoolType> deviceChanged = false;
		BoolType pollDevices = true;
		LPALCEVENTCALLBACKSOFT eventCallback = nullptr;
	};

	struct SoundDecodeData;

	struct Sound : Asset
	{
		Sound();
		~Sound();

		// Decode an audio file on a worker thread.
		void LoadAsync(QString filename, IntType resourceId, QString tempFilename = "");

		// Return whether decoded audio is ready.
		BoolType IsReady() const;

		// Upload decoded audio when an output device is available.
		void Upload();

		// Publish completed audio loads on the main thread.
		static void UpdateLoads();

		QByteArray pcm;
		ArrType waveform_max;
		ArrType waveform_min;
		ALuint alBuffer = 0;
		IntType samples = 0;
		IntType resourceId = -1;
		std::atomic<BoolType> ready = false;
		std::shared_ptr<SoundDecodeData> decode;

		static QVector<Sound*> loadingSounds;
	};

	struct SoundInstance : Asset
	{
		SoundInstance(Sound* sound, BoolType loop);
		~SoundInstance();

		Sound* sound = nullptr;
		ALuint alSource = 0;
		BoolType paused = false;
		BoolType loop = false;
		RealType gain = 1;
		RealType pitch = 1;
		RealType position = 0;

		// Start playback once the sound and output device are ready.
		void Start();

		// Start unpaused instances waiting for this sound to decode.
		static void StartPending(Sound* sound);

		// Remove instances that have finished playing.
		static void CleanSounds();

		static QVector<SoundInstance*> sounds;
	};
}
