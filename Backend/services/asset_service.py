# ==========================================
# BLACKFLYNN ASSET SERVICE
# ==========================================

from engine.asset_engine import build_assets


class AssetService:

    def __init__(self):

        self.assets = []

    def refresh(self, evidence):

        self.assets = build_assets(evidence)

        return self.assets

    def all(self):

        return self.assets

    def count(self):

        return len(self.assets)

    def get(self, target):

        for asset in self.assets:

            if asset["target"] == target:

                return asset

        return None