# WritCrateLite development

- Target World of Warcraft: Forever. Verify the TOC interface value and any affected tooltip or add-on load-order behavior in the target client.
- Use the private add-on namespace. Keep optional pricing providers behind `PriceProviders.lua` and preserve browsing when a provider is absent. Keep requirements data and cost calculation independent of UI code.
- Keep the install directory under `WritCrateLite/`. Package the runtime files, player README, license, and source notice. Install optional pricing add-ons separately.
- Install Python test dependencies using `python -m pip install --target .tools -r tests/requirements.txt`. Run `python tests/test_writ_crate.py`, `python tests/test_package.py`, and `python tools/package.py` from this checkout. Also run the paired test described in the README when changing the AuctionPriceLite integration. For release validation pass `--tag v<version>` matching the TOC version.
