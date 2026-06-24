import math
import wave
import struct
import os

def create_wav_file(filename, sample_rate, num_channels, bytes_per_sample, num_samples, sample_generator):
    os.makedirs(os.path.dirname(filename), exist_ok=True)
    wave_file = wave.open(filename, 'wb')
    wave_file.setnchannels(num_channels)
    wave_file.setsampwidth(bytes_per_sample)
    wave_file.setframerate(sample_rate)
    
    for i in range(num_samples):
        val = sample_generator(i, sample_rate)
        # Clamp value to 16-bit signed integer range
        val = max(-32768, min(32767, int(val)))
        data = struct.pack('<h', val)
        wave_file.writeframesraw(data)
        
    wave_file.close()
    print(f"Generated {filename}")

def generate_tap(filename):
    sample_rate = 44100
    duration = 0.08
    num_samples = int(duration * sample_rate)
    freq = 880.0 # A5 note
    volume = 0.4
    
    def generator(i, rate):
        t = float(i) / rate
        # Linear decay
        decay = 1.0 - (float(i) / num_samples)
        return volume * 32767.0 * math.sin(2.0 * math.pi * freq * t) * decay
        
    create_wav_file(filename, sample_rate, 1, 2, num_samples, generator)

def generate_error(filename):
    sample_rate = 44100
    duration = 0.25
    num_samples = int(duration * sample_rate)
    volume = 0.4
    
    def generator(i, rate):
        t = float(i) / rate
        # Descending frequency sweep (frequency modulation)
        progress = float(i) / num_samples
        current_freq = 150.0 - (progress * 70.0) # 150Hz down to 80Hz
        
        # We integrate frequency to get correct phase for frequency modulation
        # phase = 2 * pi * integral(f(t) dt)
        # integral(150 - 70*t/D dt) = 150*t - 35*t^2/D
        phase = 2.0 * math.pi * (150.0 * t - 35.0 * (t * t) / duration)
        
        # Square wave or dirty triangle for a "buzz" sound
        sine_val = math.sin(phase)
        # Make a buzzy sound by adding harmonics or clipping
        val = 1.0 if sine_val > 0 else -1.0
        # Smooth decay at the very end
        fade = 1.0 - max(0.0, (progress - 0.8) / 0.2) if progress > 0.8 else 1.0
        return volume * 32767.0 * val * fade
        
    create_wav_file(filename, sample_rate, 1, 2, num_samples, generator)

def generate_win(filename):
    sample_rate = 44100
    # Arpeggio: C5 (523.25), E5 (659.25), G5 (783.99), C6 (1046.50)
    notes = [523.25, 659.25, 783.99, 1046.50]
    note_duration = 0.09
    num_notes = len(notes)
    num_samples = int(note_duration * num_notes * sample_rate)
    volume = 0.4
    
    def generator(i, rate):
        t = float(i) / rate
        note_idx = int(t / note_duration)
        if note_idx >= num_notes:
            note_idx = num_notes - 1
            
        freq = notes[note_idx]
        note_t = t - (note_idx * note_duration)
        # Decay for each note
        decay = 1.0 - (note_t / note_duration)
        return volume * 32767.0 * math.sin(2.0 * math.pi * freq * note_t) * decay
        
    create_wav_file(filename, sample_rate, 1, 2, num_samples, generator)

def generate_draw(filename):
    sample_rate = 44100
    # Sad descending arpeggio: G4 (392.00), Eb4 (311.13), C4 (261.63)
    notes = [392.00, 311.13, 261.63]
    note_duration = 0.15
    num_notes = len(notes)
    num_samples = int(note_duration * num_notes * sample_rate)
    volume = 0.4
    
    def generator(i, rate):
        t = float(i) / rate
        note_idx = int(t / note_duration)
        if note_idx >= num_notes:
            note_idx = num_notes - 1
            
        freq = notes[note_idx]
        note_t = t - (note_idx * note_duration)
        # Decay for each note
        decay = 1.0 - (note_t / note_duration)
        return volume * 32767.0 * math.sin(2.0 * math.pi * freq * note_t) * decay
        
    create_wav_file(filename, sample_rate, 1, 2, num_samples, generator)

if __name__ == '__main__':
    audio_dir = os.path.join("assets", "audio")
    generate_tap(os.path.join(audio_dir, "tap.wav"))
    generate_error(os.path.join(audio_dir, "error.wav"))
    generate_win(os.path.join(audio_dir, "win.wav"))
    generate_draw(os.path.join(audio_dir, "draw.wav"))
