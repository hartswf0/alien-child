#!/bin/bash
# Rename and rotate all Alien World videos
# Creates rotated copies in 'rotated' subfolder with standardized names

set -e

# Create output directory
mkdir -p "rotated"

# Counter for sequential naming
counter=1

# Process each video
for file in *.mp4; do
    if [ -f "$file" ]; then
        # Extract prompt description from filename
        # Filenames are like: "Gen-3 Alpha Turbo XXXXXXXXXX, Prompt X Description, M 5.mp4"
        
        # Extract the descriptive part after the first comma, clean it up
        desc=$(echo "$file" | sed 's/Gen-3 Alpha Turbo [0-9]*,//' | sed 's/, M 5\.mp4//' | sed 's/^[ ,]*//' | tr -d '\n')
        
        # Shorten if too long, take first 30 chars
        if [ ${#desc} -gt 40 ]; then
            desc="${desc:0:40}"
        fi
        
        # Replace problematic characters
        desc=$(echo "$desc" | tr '/' '-' | tr ':' '-' | sed 's/  */ /g')
        
        # Format new filename with padding
        padded=$(printf "%02d" $counter)
        newname="ALIEN WORLD-${padded} - ${desc}.mp4"
        
        echo "Processing $counter/34: $file"
        echo "  -> $newname"
        
        # Rotate 90 degrees counter-clockwise (transpose=2)
        # Also re-encode to ensure compatibility
        ffmpeg -y -i "$file" -vf "transpose=2" -c:v libx264 -preset fast -crf 23 -c:a aac "rotated/$newname" 2>/dev/null
        
        ((counter++))
    fi
done

echo ""
echo "✅ Done! All $((counter-1)) videos renamed and rotated."
echo "📁 Rotated videos are in the 'rotated' folder."
