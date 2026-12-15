--!strict

export type Props = { [any]: any }

const function PickUpProps(defaultProps: Props, props: Props): Props
	const merged = table.clone(defaultProps)

	for key, value in props do
		merged[key] = value
	end

	return merged
end

return PickUpProps
