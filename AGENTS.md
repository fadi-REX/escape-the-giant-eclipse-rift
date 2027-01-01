# Escape the Giant stage checks

For every new or changed stage, look for a way to bypass the intended obstacles before calling it ready. Check idle play, straight runs and hugging edges. Check each checkpoint independently. Keep the legitimate path playable on touch.

For flight work, run tests/FlightRoutes.luau in Studio on the server and tests/FlightSync.luau and tests/FlightViews.luau on a fresh client. Include new routes in automatic discovery and provide their steering goals. Require the stationary scan and the intended route simulations to pass. Recheck the corners after one drag and release, including from the gold checkpoint. Use the same obstacle poses for display and collision. Never mask a shortcut with an invisible hitbox or an inactivity penalty.

Record what ran, failures and any untested devices. See README.md for the test procedure.
