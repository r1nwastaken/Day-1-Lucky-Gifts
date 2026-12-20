--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)
const ReactRoblox = require(ReplicatedStorage.Packages.ReactRoblox)
const UILabs = require(ReplicatedStorage.DevPackages.UILabs)

const FlyingCoins = require(script.Parent.Parent.components.FlyingCoins)

const e = React.createElement

const TARGET = Vector2.new(0.05, 0.08)

const controls = {
	-- Every change launches a group of coins
	launch = false,
	fromX = UILabs.Slider(0.5, 0, 1, 0.05),
	fromY = UILabs.Slider(0.6, 0, 1, 0.05),
}

return UILabs.CreateReactStory({
	name = "FlyingCoins",
	react = React,
	reactRoblox = ReactRoblox,
	controls = controls,
}, function(props)
	const starts, setStarts = React.useState({} :: { [number]: Vector2 })
	const lastId = React.useRef(0)

	const function remove(id: number)
		setStarts(function(current)
			const updated = table.clone(current)
			updated[id] = nil
			return updated
		end)
	end

	React.useEffect(function()
		const id = (lastId.current :: number) + 1

		lastId.current = id
		setStarts(function(current)
			const updated = table.clone(current)
			updated[id] = Vector2.new(props.controls.fromX, props.controls.fromY)
			return updated
		end)
	end, { props.controls.launch })

	return e(FlyingCoins, {
		starts = starts,
		getTarget = function()
			return TARGET
		end,
		onCoinLanded = function() end,
		onFirstLanded = function() end,
		onAllLanded = remove,
	})
end)
