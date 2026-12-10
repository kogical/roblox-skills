--!strict
-- Server entry point. List services in the order they must start; each one
-- exposes init(). Keep this file to requires and startup order only.

type Service = {
	init: () -> (),
}

const services: { Service } = {
	-- require("@self/Services/PlayerDataService"),
}

for _, service in services do
	service.init()
end
