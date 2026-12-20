--!strict

const ContentProvider = game:GetService("ContentProvider")
const ReplicatedStorage = game:GetService("ReplicatedStorage")
const SoundService = game:GetService("SoundService")

const Assets = require(ReplicatedStorage.Shared.Assets)

-- The sounds are kept, so that their audio stays in memory until it is played.
const function createSounds(): Folder
	const folder = Instance.new("Folder")
	folder.Name = "PreloadedSounds"

	for name, id in Assets.sounds :: { [string]: string } do
		const sound = Instance.new("Sound")
		sound.Name = name
		sound.SoundId = id
		sound.Parent = folder
	end

	folder.Parent = SoundService

	return folder
end

const function preload()
	const content: { any } = createSounds():GetChildren()

	for _, image in Assets.images :: { [string]: string } do
		table.insert(content, image)
	end

	ContentProvider:PreloadAsync(content)
end

-- Otherwise the first sounds play late, and the first particles can be gone before their image is loaded.
const function start()
	task.spawn(preload)
end

return { start = start }
