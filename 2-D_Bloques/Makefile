# Copyright (C) 2026 kareiku

BUILD_DIR = out
PLANTUML = plantuml

%.preproc: %.puml
	$(PLANTUML) --check-before-run --output-dir $(BUILD_DIR) --preproc --verbose $<

%.png: %.preproc
	$(PLANTUML) --check-before-run --output-dir $(BUILD_DIR) --png --verbose $<

%.svg: %.preproc
	$(PLANTUML) --check-before-run --output-dir $(BUILD_DIR) --svg --verbose $<
