# ==========================================
# BLACKFLYNN SECURITY GRID API V7
# Risk Intelligence Backend
# ==========================================


from fastapi import FastAPI, HTTPException

from fastapi.middleware.cors import CORSMiddleware

from pydantic import BaseModel

from datetime import datetime

from pathlib import Path

import subprocess

import json


from engine.risk_engine import calculate_risk




# ==========================================
# APPLICATION
# ==========================================


app = FastAPI(

    title="BLACKFLYNN SECURITY GRID",

    version="7.0",

    description="Autonomous Security Assessment Platform"

)




# ==========================================
# CORS
# ==========================================


app.add_middleware(

    CORSMiddleware,

    allow_origins=["*"],

    allow_credentials=True,

    allow_methods=["*"],

    allow_headers=["*"]

)




# ==========================================
# PATHS
# ==========================================


BASE_DIR = Path(

    r"C:\Projects\BlackFlynn"

)



EVIDENCE_FILE = (

    BASE_DIR /

    "Database" /

    "Evidence" /

    "Evidence.json"

)



REPORT_DIR = (

    BASE_DIR /

    "Reports"

)



PIPELINE_FILE = (

    BASE_DIR /

    "Core" /

    "Engine" /

    "BlackFlynn.AssessmentPipeline.psm1"

)




# ==========================================
# MODELS
# ==========================================


class AssessmentRequest(BaseModel):

    target: str

    profile: str = "Full"





# ==========================================
# HELPERS
# ==========================================


def load_json(path):


    if not path.exists():

        return []



    try:


        with open(

            path,

            "r",

            encoding="utf-8"

        ) as file:


            return json.load(file)



    except Exception:


        return []





def load_evidence():


    data = load_json(

        EVIDENCE_FILE

    )



    if isinstance(data,list):

        return data



    return []





# ==========================================
# ROOT
# ==========================================


@app.get("/")

def root():


    return {


        "platform":

        "BLACKFLYNN",


        "status":

        "ONLINE",


        "version":

        "7.0",


        "time":

        str(datetime.now())


    }





# ==========================================
# HEALTH
# ==========================================


@app.get("/health")

def health():


    return {


        "status":

        "healthy",


        "service":

        "BLACKFLYNN API",


        "version":

        "7.0"


    }





# ==========================================
# SYSTEM STATUS
# ==========================================


@app.get("/api/status")

def status():


    return {


        "platform":

        "BLACKFLYNN SECURITY GRID",


        "engine":

        "Operational",


        "api":

        "Connected",


        "risk_engine":

        "Enabled",


        "version":

        "7.0"


    }





# ==========================================
# ASSET INTELLIGENCE
# ==========================================


@app.get("/api/assets")

def assets():


    evidence = load_evidence()



    asset_map = {}



    for item in evidence:


        target = item.get(

            "Target",

            "Unknown"

        )



        asset_map[target] = {


            "target":

            target,


            "status":

            "Discovered"


        }




    return {


        "count":

        len(asset_map),


        "assets":

        list(asset_map.values())


    }





# ==========================================
# FINDINGS
# ==========================================


@app.get("/api/findings")

def findings():


    evidence = load_evidence()



    return {


        "count":

        len(evidence),


        "findings":

        evidence


    }





# ==========================================
# RISK INTELLIGENCE
# ==========================================


@app.get("/api/risk")

def risk():


    evidence = load_evidence()



    risk_items = calculate_risk(

        evidence

    )



    return {


        "count":

        len(risk_items),


        "risk":

        risk_items


    }





# ==========================================
# REPORTS
# ==========================================


@app.get("/api/reports")

def reports():


    results=[]



    if REPORT_DIR.exists():


        for file in REPORT_DIR.glob(

            "*.json"

        ):


            results.append(

                file.name

            )



    return {


        "count":

        len(results),


        "reports":

        results


    }





# ==========================================
# START ASSESSMENT
# ==========================================


@app.post("/api/assessment/start")

def start_assessment(

    request: AssessmentRequest

):


    if not PIPELINE_FILE.exists():


        raise HTTPException(

            status_code=500,

            detail="Assessment pipeline missing"

        )



    command = f"""

Import-Module '{PIPELINE_FILE}' -Force

Invoke-BlackFlynnAssessment -Target {request.target}

"""



    try:


        process = subprocess.run(

            [

                "powershell",

                "-NoProfile",

                "-Command",

                command

            ],


            capture_output=True,


            text=True,


            timeout=3600

        )



        return {


            "status":

            "completed",


            "target":

            request.target,


            "profile":

            request.profile,


            "output":

            process.stdout,


            "error":

            process.stderr


        }




    except subprocess.TimeoutExpired:


        return {


            "status":

            "timeout",


            "target":

            request.target


        }




    except Exception as error:


        return {


            "status":

            "failed",


            "error":

            str(error)


        }