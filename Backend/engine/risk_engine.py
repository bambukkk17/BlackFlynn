# ==========================================
# BLACKFLYNN RISK INTELLIGENCE ENGINE V1
# ==========================================


# Risk scoring rules


SERVICE_RISK = {


    445: {

        "severity":"HIGH",

        "score":8,

        "reason":

        "SMB exposure detected"

    },


    139: {

        "severity":"MEDIUM",

        "score":6,

        "reason":

        "NetBIOS exposure detected"

    },


    135: {

        "severity":"MEDIUM",

        "score":5,

        "reason":

        "RPC service exposed"

    }


}




def calculate_risk(findings):


    results=[]



    for finding in findings:



        port = finding.get(

            "Port"

        )



        rule = SERVICE_RISK.get(

            port,

            {

                "severity":"LOW",

                "score":2,

                "reason":

                "Unknown service exposure"

            }

        )





        results.append({



            "target":

            finding.get(

                "Target",

                "Unknown"

            ),



            "service":

            finding.get(

                "Service",

                "Unknown"

            ),



            "port":

            port,



            "severity":

            rule["severity"],



            "score":

            rule["score"],



            "reason":

            rule["reason"]



        })



    return results