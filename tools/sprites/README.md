# Sprite pipeline

Characters are sculpted as 3D shapes in shaders, rendered on the GPU at four times their final size, then turned into pixel art with Codixel. To change a design, edit its `.gdshader`. To change poses or frame counts, edit `sprites.json`.

    GODOT="$LOCALAPPDATA/Programs/Godot/4.6.3/Godot_v4.6.3-stable_win64_console.exe"
    NODE="$LOCALAPPDATA/Programs/nodejs/node-v24.24.0-win-x64/node.exe"
    mkdir -p artifacts/frames
    "$GODOT" --path tools/sprites -- "$(pwd -W)/artifacts/frames"
    "$NODE" tools/sprites/pack.js artifacts/frames assets/sprites
    "$NODE" tools/sprites/textures.js assets/textures

Add a sprite name as the last argument of the first two programs to rebuild only sprites whose name starts with it.
