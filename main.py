import os
import subprocess
import requests
import shutil
import math
import glob

# --- CONFIGURATION ---
API_KEY = ""
INPUT_DIR = "input_videos"
OUTPUT_DIR = "output_variants"
TEMP_DIR = "temp_processing"

# Define the 5 Variants
VARIANTS = [
    {"name": "Pablo",   "voice_id": "OhisAd2u8Q6qSA4xXAAT", "speed": 1.00, "filter": None}, 
    {"name": "Josh",    "voice_id": "Rsz5u2Huh1hPlPr0oxRQ", "speed": 1.01, "filter": "eq=contrast=1.1"},
    {"name": "Michael", "voice_id": "dfpTJ8gngbfXIon7bId3", "speed": 0.99, "filter": "eq=saturation=1.2"},
    {"name": "Ryan",    "voice_id": "4e32WqNVWRquDa1OcRYZ", "speed": 1.02, "filter": "unsharp=5:5:1.0"},
    {"name": "Brad",    "voice_id": "f5HLTX707KIM4SzJYzSz", "speed": 0.98, "filter": "eq=gamma=1.1"}
]

# Ensure directories exist
os.makedirs(INPUT_DIR, exist_ok=True)
os.makedirs(OUTPUT_DIR, exist_ok=True)
if os.path.exists(TEMP_DIR): shutil.rmtree(TEMP_DIR)
os.makedirs(TEMP_DIR)

def run_ffmpeg(command):
    """Helper to run ffmpeg commands quietly"""
    subprocess.run(command, shell=True, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def get_audio_duration(file_path):
    """Get duration in seconds"""
    cmd = f"ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 {file_path}"
    result = subprocess.check_output(cmd, shell=True)
    return float(result.strip())

def process_video(INPUT_VIDEO):
    print(f"--- Processing {INPUT_VIDEO} ---")
    
    # 1. Extract Base Audio
    base_audio = f"{TEMP_DIR}/source_audio.mp3"
    run_ffmpeg(f"ffmpeg -i {INPUT_VIDEO} -vn -acodec libmp3lame -q:a 2 {base_audio}")
    
    # 2. Check Duration & Chunk if needed (ElevenLabs limit is ~300s)
    duration = get_audio_duration(base_audio)
    chunk_files = []
    
    if duration > 290:
        print(f"Audio is {duration}s. Splitting into chunks...")
        # Split into 290s chunks
        run_ffmpeg(f"ffmpeg -i {base_audio} -f segment -segment_time 290 -c copy {TEMP_DIR}/chunk_%03d.mp3")
        chunk_files = sorted([os.path.join(TEMP_DIR, f) for f in os.listdir(TEMP_DIR) if f.startswith("chunk_")])
    else:
        chunk_files = [base_audio]

    # 3. Loop through Variants
    for v in VARIANTS:
        print(f"generating variant: {v['name']}...")
        
        # A. Process Audio Chunks with ElevenLabs
        processed_chunks = []
        for idx, chunk_path in enumerate(chunk_files):
            output_chunk = f"{TEMP_DIR}/{v['name']}_chunk_{idx}.mp3"
            
            # Read chunk binary
            with open(chunk_path, 'rb') as f:
                audio_data = f.read()
            
            # Send to ElevenLabs Speech-to-Speech
            url = f"https://api.elevenlabs.io/v1/speech-to-speech/{v['voice_id']}"
            headers = {"xi-api-key": API_KEY}
            data = {"model_id": "eleven_english_sts_v2"}
            files = {"audio": audio_data}
            
            response = requests.post(url, headers=headers, data=data, files=files)
            
            if response.status_code == 200:
                with open(output_chunk, 'wb') as f:
                    f.write(response.content)
                processed_chunks.append(output_chunk)
            else:
                print(f"Error processing chunk for {v['name']}: {response.text}")
                return # Stop if API fails

        # B. Merge Audio Chunks Back Together
        merged_audio = f"{TEMP_DIR}/{v['name']}_merged.mp3"
        concat_list = f"{TEMP_DIR}/concat_list.txt"
        with open(concat_list, 'w') as f:
            for p in processed_chunks:
                f.write(f"file '{os.path.abspath(p)}'\n")
        
        run_ffmpeg(f"ffmpeg -f concat -safe 0 -i {concat_list} -c copy {merged_audio}")

        # C. Create Final Video (Apply Speed & Filters in ONE command)
        final_output = f"{OUTPUT_DIR}/{v['name']}_final.mp4"
        
        # Calculate Video Speed Factor (setpts is inverse of speed)
        # e.g., Speed 1.01 (faster) -> setpts=0.99
        video_speed_val = 1 / v['speed']
        
        if v['name'] == "Pablo":
            # Simple merge for Pablo (Clean)
            cmd = (f"ffmpeg -i {INPUT_VIDEO} -i {merged_audio} "
                   f"-map 0:v -map 1:a -c:v copy -shortest -y {final_output}")
        else:
            # Complex filter for others (Speed + Audio Speed + Visual Filter)
            # [0:v] -> Video Input, [1:a] -> Audio Input
            video_filter = f"setpts={video_speed_val}*PTS"
            if v['filter']:
                video_filter += f",{v['filter']}"
            
            # Note: We apply audio speed to the generated voice to match the video speed adjustment
            audio_filter = f"atempo={v['speed']}"
            
            cmd = (f"ffmpeg -i {INPUT_VIDEO} -i {merged_audio} "
                   f"-filter_complex \"[0:v]{video_filter}[v];[1:a]{audio_filter}[a]\" "
                   f"-map \"[v]\" -map \"[a]\" -shortest -y {final_output}")

        run_ffmpeg(cmd)
        print(f"-> Saved: {final_output}")

    # Cleanup: Remove temp directory AND delete the input video
    shutil.rmtree(TEMP_DIR)
    if os.path.exists(INPUT_VIDEO):
        os.remove(INPUT_VIDEO)
        print(f"Deleted input video: {INPUT_VIDEO}")
    print("Done!")

if __name__ == "__main__":
    # Find the first video in the input directory
    video_extensions = ['*.mp4', '*.avi', '*.mov', '*.mkv', '*.flv', '*.wmv']
    video_files = []
    for ext in video_extensions:
        video_files.extend(glob.glob(os.path.join(INPUT_DIR, ext)))
    
    if not video_files:
        print(f"ERROR: No video files found in '{INPUT_DIR}/' folder!")
        print("Please place a video file in the input_videos folder and try again.")
    else:
        input_video = video_files[0]  # Take the first video found
        process_video(input_video)