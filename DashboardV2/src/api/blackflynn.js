// ==========================================
// BLACKFLYNN API CLIENT V2
// FastAPI Communication Layer
// ==========================================


import axios from "axios";



// ==========================================
// API CONFIGURATION
// ==========================================


const API = axios.create({

    baseURL: "http://127.0.0.1:8000",

    headers: {

        "Content-Type": "application/json"

    }

});



// ==========================================
// SYSTEM STATUS
// ==========================================


export async function getStatus(){


    const response = await API.get(

        "/api/status"

    );


    return response.data;


}




// ==========================================
// ASSETS
// ==========================================


export async function getAssets(){


    const response = await API.get(

        "/api/assets"

    );


    return response.data;


}




// ==========================================
// FINDINGS
// ==========================================


export async function getFindings(){


    const response = await API.get(

        "/api/findings"

    );


    return response.data;


}




// ==========================================
// RISK
// ==========================================


export async function getRisk(){


    const response = await API.get(

        "/api/risk"

    );


    return response.data;


}




// ==========================================
// REPORTS
// ==========================================


export async function getReports(){


    const response = await API.get(

        "/api/reports"

    );


    return response.data;


}




// ==========================================
// START ASSESSMENT
// ==========================================


export async function startAssessment(

    target,

    profile = "Full"

){


    const response = await API.post(

        "/api/assessment/start",

        {

            target: target,

            profile: profile

        }

    );



    return response.data;


}




// ==========================================
// API HEALTH CHECK
// ==========================================


export async function healthCheck(){


    const response = await API.get(

        "/health"

    );


    return response.data;


}



// ==========================================
// EXPORT API CLIENT
// ==========================================


export default API;