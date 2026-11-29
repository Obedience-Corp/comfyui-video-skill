# Show available recipes.
default:
    @just --list

# Run the script against a fake localhost ComfyUI; no real server, models or GPU.
test:
    python3 -I -B -m unittest discover -s tests -p 'test_*.py' -v
