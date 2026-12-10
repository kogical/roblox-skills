--!strict
-- Client entry point. List controllers in the order they must start; each one
-- exposes init(). Keep this file to requires and startup order only.

type Controller = {
	init: () -> (),
}

const controllers: { Controller } = {
	-- require("@self/Controllers/InputController"),
}

for _, controller in controllers do
	controller.init()
end
