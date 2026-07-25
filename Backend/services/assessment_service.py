# ==========================================
# BLACKFLYNN ASSESSMENT SERVICE
# ==========================================

from pathlib import Path
import subprocess


class AssessmentService:

    def __init__(self):

        self.base_path = Path(r"C:\Projects\BlackFlynn")

        self.pipeline = (
            self.base_path /
            "Core" /
            "Engine" /
            "BlackFlynn.AssessmentPipeline.psm1"
        )


    def run(self, target, profile="Full"):

        if not self.pipeline.exists():

            return {
                "status": "failed",
                "error": "Assessment pipeline not found."
            }


        command = f"""
Import-Module '{self.pipeline}' -Force
Invoke-BlackFlynnAssessment -Target "{target}"
"""


        try:

            process = subprocess.run(

                [
                    "powershell",
                    "-NoProfile",
                    "-ExecutionPolicy",
                    "Bypass",
                    "-Command",
                    command
                ],

                capture_output=True,
                text=True,
                timeout=7200

            )


            return {

                "status": "completed"
                if process.returncode == 0
                else "failed",

                "target": target,

                "profile": profile,

                "stdout": process.stdout,

                "stderr": process.stderr,

                "returncode": process.returncode

            }


        except subprocess.TimeoutExpired:

            return {

                "status": "timeout",

                "target": target

            }


        except Exception as ex:

            return {

                "status": "failed",

                "error": str(ex)

            }