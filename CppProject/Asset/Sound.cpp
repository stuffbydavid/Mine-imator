#include "Sound.hpp"

#include "AppHandler.hpp"
#include "Generated/Scripts.hpp"

#include <limits>
#include <QRunnable>
#include <QThreadPool>

extern "C"
{
	#include <libavutil/channel_layout.h>
	#include <libavutil/opt.h>
	#include <libavutil/mathematics.h>
	#include <libavcodec/avcodec.h>
	#include <libavformat/avformat.h>
	#include <libswresample/swresample.h>
}

#define STREAM_AUDIO_SAMPLE_RATE		44100
#define STREAM_AUDIO_SAMPLE_FORMAT		AV_SAMPLE_FMT_S16
#define STREAM_AUDIO_CHANNEL_LAYOUT		AV_CH_LAYOUT_STEREO
#define STREAM_AUDIO_CHANNELS			2

namespace CppProject
{
	void AudioHandler::Init()
	{
		DEBUG("Initialize OpenAL");

		Update();

		// Register notifications after the audio backend has been initialized
		if (alcIsExtensionPresent(nullptr, "ALC_SOFT_system_events"))
		{
			auto eventSupported = reinterpret_cast<LPALCEVENTISSUPPORTEDSOFT>(alcGetProcAddress(nullptr, "alcEventIsSupportedSOFT"));
			auto control = reinterpret_cast<LPALCEVENTCONTROLSOFT>(alcGetProcAddress(nullptr, "alcEventControlSOFT"));
			auto callback = reinterpret_cast<LPALCEVENTCALLBACKSOFT>(alcGetProcAddress(nullptr, "alcEventCallbackSOFT"));
			
			if (eventSupported && control && callback)
			{
				// Poll when the backend cannot report every playback device change
				const ALCenum eventTypes[] = { ALC_EVENT_TYPE_DEFAULT_DEVICE_CHANGED_SOFT, ALC_EVENT_TYPE_DEVICE_ADDED_SOFT, ALC_EVENT_TYPE_DEVICE_REMOVED_SOFT };
				QVector<ALCenum> events;
				for (ALCenum type : eventTypes)
					if (eventSupported(type, ALC_PLAYBACK_DEVICE_SOFT) == ALC_EVENT_SUPPORTED_SOFT)
						events.append(type);

				if (!events.isEmpty())
				{
					callback(DeviceEvent, this);
					if (control(events.size(), events.constData(), ALC_TRUE))
					{
						eventCallback = callback;
						pollDevices = (events.size() != 3);
						deviceChanged.store(true, std::memory_order_relaxed);
					}
					else
						callback(nullptr, nullptr);
				}
			}
		}

		if (!supported)
			DEBUG("No audio output available, waiting for a device");
	}

	AudioHandler::~AudioHandler()
	{
		// Unregister before destroying the callback's owner or audio device
		if (eventCallback)
			eventCallback(nullptr, nullptr);

		if (context)
		{
			alcMakeContextCurrent(nullptr);
			alcDestroyContext(context);
		}

		if (device)
			alcCloseDevice(device);
	}

	void ALC_APIENTRY AudioHandler::DeviceEvent(ALCenum, ALCenum deviceType, ALCdevice*, ALCsizei, const ALCchar*, void* userParam) noexcept
	{
		if (deviceType == ALC_PLAYBACK_DEVICE_SOFT)
			static_cast<AudioHandler*>(userParam)->deviceChanged.store(true, std::memory_order_relaxed);
	}

	void AudioHandler::Update()
	{
		auto now = std::chrono::steady_clock::now();
		if (now < checkTime && !deviceChanged.load(std::memory_order_relaxed))
			return;

		BoolType changed = deviceChanged.exchange(false, std::memory_order_relaxed);
		checkTime = now + std::chrono::seconds(1);

		// Check the connection even when no system device event was reported
		if (context)
		{
			ALCint connected = ALC_TRUE;
			if (alcIsExtensionPresent(device, "ALC_EXT_disconnect"))
				alcGetIntegerv(device, ALC_CONNECTED, 1, &connected);

			supported = (connected != ALC_FALSE);
		}

		// Refresh enumeration only after a change, a disconnect or a fallback poll
		if (changed || pollDevices || !supported)
		{
			ALCenum nameType = ALC_DEFAULT_DEVICE_SPECIFIER;
			if (alcIsExtensionPresent(nullptr, "ALC_ENUMERATE_ALL_EXT"))
			{
				alcGetString(nullptr, ALC_ALL_DEVICES_SPECIFIER);
				nameType = ALC_DEFAULT_ALL_DEVICES_SPECIFIER;
			}

			defaultDeviceName = QString::fromUtf8(alcGetString(nullptr, nameType));
		}

		if (context)
		{
			if (supported && defaultDeviceName == deviceName)
				return;

			// Reopen without discarding existing buffers or sources
			if (!alcIsExtensionPresent(device, "ALC_SOFT_reopen_device"))
				return;

			auto reopen = reinterpret_cast<LPALCREOPENDEVICESOFT>(alcGetProcAddress(device, "alcReopenDeviceSOFT"));
			if (!reopen || !reopen(device, nullptr, nullptr))
				return;
		}
		else
		{
			device = alcOpenDevice(nullptr);
			if (!device)
				return;

			context = alcCreateContext(device, nullptr);
			if (!context || !alcMakeContextCurrent(context))
			{
				if (context)
					alcDestroyContext(context);

				alcCloseDevice(device);
				context = nullptr;
				device = nullptr;
				return;
			}

			// Preserve playback on disconnect when this optional extension is available
			if (alIsExtensionPresent("AL_SOFTX_hold_on_disconnect"))
				alDisable(alGetEnumValue("AL_STOP_SOURCES_ON_DISCONNECT_SOFT"));
		}

		supported = true;
		if (alcIsExtensionPresent(device, "ALC_EXT_disconnect"))
		{
			ALCint connected = ALC_TRUE;
			alcGetIntegerv(device, ALC_CONNECTED, 1, &connected);
			supported = (connected != ALC_FALSE);
		}

		if (!supported)
			return;

		deviceName = defaultDeviceName;
		DEBUG("Audio output: " + deviceName);

		for (SoundInstance* instance : SoundInstance::sounds)
			if (!instance->paused)
				instance->Start();
	}

	struct SoundDecodeData
	{
		std::atomic<BoolType> complete = false;
		BoolType success = false;
		QByteArray pcm;
		QVector<RealType> waveformMax;
		QVector<RealType> waveformMin;
		IntType samples = 0;
		QString error;
	};

	// Decode audio without accessing application state
	static void DecodeSound(QString filename, SoundDecodeData& decoded)
	{
		AVFormatContext* formatContext = nullptr;
		const AVCodec* codec = nullptr;
		AVCodecContext* codecContext = nullptr;
		SwrContext* swrContext = nullptr;
		AVFrame* decodedFrame = nullptr;
		uint8_t* convertedData = nullptr;
		AVPacket* inPacket = nullptr;

		BoolType success = false;
		try
		{
			std::string filenameStd = filename.toStdString();

			// Get format from audio file
			formatContext = avformat_alloc_context();
			if (avformat_open_input(&formatContext, filenameStd.c_str(), nullptr, nullptr) != 0)
				throw "avformat_open_input failed";

			if (avformat_find_stream_info(formatContext, nullptr) < 0)
				throw "avformat_find_stream_info failed";

			codecContext = avcodec_alloc_context3(nullptr);
			
			IntType streamIndex = -1;
			for (IntType i = 0; i < formatContext->nb_streams; i++)
			{
				AVCodecParameters* par = formatContext->streams[i]->codecpar;
				if (par->codec_type == AVMEDIA_TYPE_AUDIO)
				{
					codec = avcodec_find_decoder(par->codec_id);
					if (!codec)
						throw "avcodec_find_decoder failed";

					if (avcodec_parameters_to_context(codecContext, par) < 0)
						throw "avcodec_parameters_to_context failed";
					
					streamIndex = i;
					break;
				}
			}

			if (!codec)
				throw "No codec found";

			// Reserve decoded PCM from the input duration
			AVStream* inputStream = formatContext->streams[streamIndex];
			AVRational outputTimeBase = { 1, STREAM_AUDIO_SAMPLE_RATE };
			AVRational timeBase = { 1, AV_TIME_BASE };
			
			IntType duration = 0;
			if (inputStream->duration != AV_NOPTS_VALUE)
				duration = av_rescale_q(inputStream->duration, inputStream->time_base, outputTimeBase);
			else if (formatContext->duration != AV_NOPTS_VALUE)
				duration = av_rescale_q(formatContext->duration, timeBase, outputTimeBase);

			IntType bytesPerSample = STREAM_AUDIO_CHANNELS * sizeof(int16_t);
			if (duration > 0 && duration <= std::numeric_limits<int>::max() / bytesPerSample)
				decoded.pcm.reserve((int)(duration * bytesPerSample));

			IntType peakSize = STREAM_AUDIO_SAMPLE_RATE / sample_avg_per_sec;
			if (duration > 0)
			{
				IntType peakCapacity = duration / peakSize + 1;
				decoded.waveformMax.reserve((int)peakCapacity);
				decoded.waveformMin.reserve((int)peakCapacity);
			}
			
			IntType peakSamples = 0;
			int16_t peakMax = 0, peakMin = 0;

			// Open codec of the audio file
			if (avcodec_open2(codecContext, codec, nullptr) < 0)
				throw "avcodec_open2 failed";

			// Prepare resampling
			swrContext = swr_alloc();
			if (!swrContext)
				throw "swr_alloc failed";

			av_opt_set_chlayout(swrContext, "in_chlayout", &codecContext->ch_layout, 0);
			av_opt_set_int(swrContext, "in_sample_rate", codecContext->sample_rate, 0);
			av_opt_set_sample_fmt(swrContext, "in_sample_fmt", codecContext->sample_fmt, 0);

			av_opt_set_int(swrContext, "out_channel_count", STREAM_AUDIO_CHANNELS, 0);
			av_opt_set_int(swrContext, "out_channel_layout", STREAM_AUDIO_CHANNEL_LAYOUT, 0);
			av_opt_set_int(swrContext, "out_sample_rate", STREAM_AUDIO_SAMPLE_RATE, 0);
			av_opt_set_sample_fmt(swrContext, "out_sample_fmt", STREAM_AUDIO_SAMPLE_FORMAT, 0);

			if (swr_init(swrContext))
				throw "swr_init failed";

			// Create packet
			inPacket = av_packet_alloc();
			if (!inPacket)
				throw "av_packet_alloc failed";

			// Prepare to read data
			decodedFrame = av_frame_alloc();
			if (!decodedFrame)
				throw "av_packet_alloc failed";

			IntType convertedCapacity = 0;
			auto allocateConverted = [&](IntType capacity)
			{
				if (capacity <= convertedCapacity)
					return;

				av_freep(&convertedData);
				if (av_samples_alloc(&convertedData, nullptr, STREAM_AUDIO_CHANNELS, capacity, STREAM_AUDIO_SAMPLE_FORMAT, 1) < 0)
					throw "av_samples_alloc failed";
				
				convertedCapacity = capacity;
			};

			auto writeConverted = [&](IntType outSamples)
			{
				if (outSamples <= 0)
					return;

				IntType bufferSize = av_samples_get_buffer_size(nullptr, STREAM_AUDIO_CHANNELS, outSamples, STREAM_AUDIO_SAMPLE_FORMAT, 1);
				if (bufferSize < 0)
					throw "av_samples_get_buffer_size failed";

				const int16_t* data = (const int16_t*)convertedData;
				for (IntType sample = 0; sample < outSamples; sample++)
				{
					int16_t channel1 = data[sample * STREAM_AUDIO_CHANNELS];
					int16_t channel2 = data[sample * STREAM_AUDIO_CHANNELS + 1];
					
					peakMax = std::max(peakMax, std::max(channel1, channel2));
					peakMin = std::min(peakMin, std::min(channel1, channel2));
					
					if (++peakSamples == peakSize)
					{
						decoded.waveformMax.append((RealType)peakMax / sample_max);
						decoded.waveformMin.append((RealType)peakMin / sample_max);
						
						peakSamples = 0;
						peakMax = 0;
						peakMin = 0;
					}
				}

				decoded.pcm.append((const char*)convertedData, (int)bufferSize);
				decoded.samples += outSamples;
			};

			auto convertFrame = [&]()
			{
				IntType outCapacity = av_rescale_rnd(
					swr_get_delay(swrContext, codecContext->sample_rate) + decodedFrame->nb_samples,
					STREAM_AUDIO_SAMPLE_RATE,
					codecContext->sample_rate,
					AV_ROUND_UP
				);
				
				if (outCapacity <= 0)
					return;

				allocateConverted(outCapacity);

				IntType outSamples = swr_convert(swrContext, &convertedData, outCapacity, (const uint8_t**)decodedFrame->extended_data, decodedFrame->nb_samples);
				if (outSamples < 0)
					throw "swr_convert failed";
				
				writeConverted(outSamples);
			};

			auto receiveFrames = [&]()
			{
				while (true)
				{
					IntType result = avcodec_receive_frame(codecContext, decodedFrame);
					if (result == AVERROR(EAGAIN) || result == AVERROR_EOF)
						break;
					else if (result < 0)
						throw "avcodec_receive_frame failed";

					try
					{
						convertFrame();
					}
					catch (...)
					{
						av_frame_unref(decodedFrame);
						throw;
					}
					
					av_frame_unref(decodedFrame);
				}
			};

			// Read and decode audio packets
			while (av_read_frame(formatContext, inPacket) >= 0)
			{
				if (inPacket->stream_index != streamIndex)
				{
					av_packet_unref(inPacket);
					continue;
				}

				IntType result = avcodec_send_packet(codecContext, inPacket);
				if (result == AVERROR(EAGAIN))
				{
					receiveFrames();
					result = avcodec_send_packet(codecContext, inPacket);
				}
				
				av_packet_unref(inPacket);
				
				if (result < 0)
					throw "avcodec_send_packet failed";

				receiveFrames();
			}

			// Flush decoder
			IntType result = avcodec_send_packet(codecContext, nullptr);
			if (result == AVERROR(EAGAIN))
			{
				receiveFrames();
				result = avcodec_send_packet(codecContext, nullptr);
			}
			
			if (result < 0 && result != AVERROR_EOF)
				throw "avcodec_send_packet flush failed";
			
			receiveFrames();

			// Drain delayed resampler samples
			while (true)
			{
				IntType outCapacity = av_rescale_rnd(
					swr_get_delay(swrContext, codecContext->sample_rate),
					STREAM_AUDIO_SAMPLE_RATE,
					codecContext->sample_rate,
					AV_ROUND_UP
				);
				
				if (outCapacity <= 0)
					break;

				allocateConverted(outCapacity);

				IntType outSamples = swr_convert(swrContext, &convertedData, outCapacity, nullptr, 0);
				
				if (outSamples == 0)
					break;
				else if (outSamples < 0)
					throw "swr_convert failed";
				
				writeConverted(outSamples);
			}

			// Add the partial final waveform peak
			decoded.waveformMax.append(peakSamples ? (RealType)peakMax / sample_max : 0);
			decoded.waveformMin.append(peakSamples ? (RealType)peakMin / sample_max : 0);
			success = true;
		}
		catch (const char* err)
		{
			decoded.error = err;
			decoded.samples = 0;
			decoded.pcm.clear();
			decoded.waveformMax.clear();
			decoded.waveformMin.clear();
		}

		// Cleanup
		if (decodedFrame)
			av_frame_free(&decodedFrame);

		if (swrContext)
			swr_free(&swrContext);

		if (codecContext)
			avcodec_free_context(&codecContext);

		if (formatContext)
			avformat_close_input(&formatContext);

		if (convertedData)
			av_freep(&convertedData);

		if (inPacket)
			av_packet_free(&inPacket);

		decoded.success = success;
	}

	QVector<Sound*> Sound::loadingSounds;

	// Limit concurrent audio decode jobs
	static QThreadPool& SoundDecodePool()
	{
		static QThreadPool pool;
		static BoolType initialized = false;
		if (!initialized)
		{
			pool.setMaxThreadCount(2);
			initialized = true;
		}

		return pool;
	}

	struct SoundDecodeTask : QRunnable
	{
		SoundDecodeTask(QString filename, QString tempFilename, std::shared_ptr<SoundDecodeData> data) : filename(filename), tempFilename(tempFilename), data(data)
		{
		}

		void run() override
		{
			// Decode result outside the main thread
			DecodeSound(filename, *data);

			// Delete temporary source after decode
			if (!tempFilename.isEmpty())
				QFile::remove(tempFilename);

			data->complete.store(true, std::memory_order_release);
		}

		QString filename;
		QString tempFilename;
		std::shared_ptr<SoundDecodeData> data;
	};

	Sound::Sound() : Asset(ID_Sound)
	{
	}

	void Sound::LoadAsync(QString filename, IntType resourceId, QString tempFilename)
	{
		// Keep decoding data alive if the sound is destroyed
		this->resourceId = resourceId;
		decode = std::make_shared<SoundDecodeData>();
		loadingSounds.append(this);

		SoundDecodePool().start(new SoundDecodeTask(filename, tempFilename, decode));
	}

	BoolType Sound::IsReady() const
	{
		// Read state without accessing worker data
		return ready.load(std::memory_order_acquire);
	}

	void Sound::Upload()
	{
		if (alBuffer || pcm.isEmpty() || !App->audio.supported)
			return;

		// Upload decoded PCM when an audio output is available
		alGenBuffers(1, &alBuffer);
		if (alBuffer)
			alBufferData(alBuffer, AL_FORMAT_STEREO16, pcm.constData(), pcm.size(), sample_rate_);
	}

	void Sound::UpdateLoads()
	{
		// Publish completed worker jobs on the main thread
		for (IntType i = loadingSounds.size() - 1; i >= 0; i--)
		{
			Sound* sound = loadingSounds[i];
			std::shared_ptr<SoundDecodeData> data = sound->decode;
			if (!data || !data->complete.load(std::memory_order_acquire))
				continue;

			obj_resource* res = ObjTypeOpt(obj_resource, sound->resourceId);

			// Drop cancelled or failed loads
			if (!res || res->sound_index != sound->id || !data->success || data->pcm.isEmpty())
			{
				if (res && res->sound_index == sound->id)
				{
					res->sound_index = null_;
					res->sound_samples = 0;
					error("errorloadaudio");
				}

				auto sounds = SoundInstance::sounds;
				for (SoundInstance* instance : sounds)
					if (instance->sound == sound)
						delete instance;

				delete sound;
				
				continue;
			}

			// Transfer decoded data to the main thread's sound
			sound->pcm = std::move(data->pcm);
			sound->samples = data->samples;
			sound->waveform_max.vec.Alloc(data->waveformMax.size());
			sound->waveform_min.vec.Alloc(data->waveformMin.size());
			
			for (RealType sample : data->waveformMax)
				sound->waveform_max.Append(sample);
			
			for (RealType sample : data->waveformMin)
				sound->waveform_min.Append(sample);

			sound->Upload();

			// Publish complete waveform data to the resource
			res->sound_samples = sound->samples;
			res->sound_max_sample = sound->waveform_max;
			res->sound_min_sample = sound->waveform_min;
			
			sound->ready.store(true, std::memory_order_release);
			res->ready = true;
			res->load_stage = "";
			sound->decode.reset();
			
			loadingSounds.removeAt(i);

			// Start playback requested while decoding
			SoundInstance::StartPending(sound);
			
			tl_update_length();
		}
	}

	Sound::~Sound()
	{
		loadingSounds.removeOne(this);

		if (alBuffer)
			alDeleteBuffers(1, &alBuffer);
	}

	QVector<SoundInstance*> SoundInstance::sounds;

	SoundInstance::SoundInstance(Sound* sound, BoolType loop) : Asset(ID_SoundInstance)
	{
		this->sound = sound;
		this->loop = loop;

		sounds.append(this);

		Start();
	}

	SoundInstance::~SoundInstance()
	{
		if (alSource)
		{
			alSourceStop(alSource);
			alDeleteSources(1, &alSource);
		}

		sounds.removeOne(this);
	}

	void SoundInstance::Start()
	{
		if (alSource || !sound->IsReady() || !App->audio.supported)
			return;

		sound->Upload();
		if (!sound->alBuffer)
			return;

		alGenSources(1, &alSource);
		if (!alSource)
			return;

		alSourcef(alSource, AL_PITCH, pitch);
		alSourcef(alSource, AL_GAIN, gain);
		alSource3f(alSource, AL_POSITION, 0, 0, 0);
		alSource3f(alSource, AL_VELOCITY, 0, 0, 0);
		alSourcei(alSource, AL_LOOPING, loop);
		alSourcei(alSource, AL_BUFFER, sound->alBuffer);
		alSourcef(alSource, AL_SEC_OFFSET, position);
		alSourcePlay(alSource);
	}

	void SoundInstance::StartPending(Sound* sound)
	{
		auto sounds = SoundInstance::sounds;
		for (SoundInstance* instance : sounds)
			if (instance->sound == sound && !instance->paused)
				instance->Start();
	}

	void SoundInstance::CleanSounds()
	{
		auto sounds = SoundInstance::sounds;
		for (SoundInstance* sound : sounds)
		{
			if (!sound->alSource)
				continue;

			ALint state;
			alGetSourcei(sound->alSource, AL_SOURCE_STATE, &state);

			if (state == AL_STOPPED)
				delete sound;
		}
	}
}
