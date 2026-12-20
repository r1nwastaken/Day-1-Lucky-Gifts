set windows-shell := ["powershell.exe", "-NoLogo", "-Command"]

dev:
    rojo build dev.project.json -o build/dev.new.rbxl
    lune run scripts/update-place dev.project.json build/dev.new.rbxl build/dev.rbxl

serve:
    rojo serve dev.project.json

assets:
    $env:ROBLOX_STUDIO_PATH = "$env:LOCALAPPDATA\Roblox"; asphalt sync studio

network:
    blink network/network -y

test:
    jest-roblox-cli
