--!strict

const ReplicatedStorage = game:GetService("ReplicatedStorage")

const React = require(ReplicatedStorage.Packages.React)

const UIComponents = require(script.Parent.Parent.components.ui)

const ScreenGui = UIComponents.ScreenGui

const e = React.createElement

const function App()
	return e(ScreenGui, {})
end

return App
