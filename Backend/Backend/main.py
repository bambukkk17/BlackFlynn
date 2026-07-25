from fastapi import FastAPI
from datetime import datetime
import json
import os


app = FastAPI(
    title="BLACKFLYNN API",
    version="1.0"
)


REPORT_PATH="../Reports"



@app.get("/")
def root():

    return {
        "platform":"BLACKFLYNN",
        "status":"online",
        "time":str(datetime.now())
    }



@app.get("/api/status")
def status():

    return {
        "platform":"BLACKFLYNN",
        "engine":"Operational",
        "version":"1.0"
    }



@app.get("/api/reports")
def reports():

    if not os.path.exists(REPORT_PATH):
        return []

    files=os.listdir(REPORT_PATH)

    return {
        "reports":files
    }



@app.get("/api/findings")
def findings():

    results=[]


    if not os.path.exists(REPORT_PATH):
        return results


    for file in os.listdir(REPORT_PATH):

        if file.endswith(".json"):

            try:

                with open(
                    os.path.join(REPORT_PATH,file),
                    "r"
                ) as f:

                    data=json.load(f)


                if "Findings" in data:

                    results.extend(
                        data["Findings"]
                    )


            except:
                pass


    return results



@app.get("/api/assets")
def assets():

    return {
        "assets":"connected"
    }



@app.get("/api/risk")
def risk():

    return {
        "risk_engine":"connected"
    }