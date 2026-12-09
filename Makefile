GODOT ?= godot
PROJECT_PATH ?= .

.PHONY: help run import check validate clean

help: ## Show available targets
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

run: ## Launch Pencil Racer in Godot
	$(GODOT) --path $(PROJECT_PATH)

import: ## Import project resources headlessly
	$(GODOT) --headless --path $(PROJECT_PATH) --import --quit

check: import ## Run headless import and startup verification
	$(GODOT) --headless --path $(PROJECT_PATH) --quit

validate: ## Verify project.godot, scripts, scenes, and res:// asset paths
	@python3 -c 'import os, re; cfg = open("project.godot", encoding="utf-8").read(); m = re.search(r"run/main_scene=\"res://([^\"]+)\"", cfg); assert m and os.path.isfile(m.group(1)), "Missing main scene"; files = [os.path.join(r, f) for r, _, fs in os.walk(".") if ".git" not in r and ".godot" not in r for f in fs if f.endswith((".gd", ".tscn", ".tres"))]; missing = [(p, ref) for p in files for ref in re.findall(r"res://([A-Za-z0-9_./-]+)", open(p, encoding="utf-8", errors="ignore").read()) if not os.path.exists(ref)]; assert not missing, f"Broken res:// references: {missing}"; print(f"Validated project.godot and {len(files)} Godot source/scene files.")'

clean: ## Remove generated .godot cache directory
	rm -rf .godot
