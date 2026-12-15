set windows-shell := ["powershell.exe", "-NoLogo", "-Command"]

dev:
    rojo build dev.project.json -o build/dev.rbxl

serve:
    rojo serve dev.project.json
