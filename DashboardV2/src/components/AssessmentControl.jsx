// ==========================================
// BLACKFLYNN ASSESSMENT CONTROL V1
// Full Dashboard Assessment Launcher
// ==========================================


import { useState } from "react";

import { startAssessment } from "../api/blackflynn";



function AssessmentControl(){


    const [target, setTarget] = useState(
        "192.168.0.159"
    );


    const [profile, setProfile] = useState(
        "Full"
    );


    const [result, setResult] = useState(null);


    const [running, setRunning] = useState(false);



    async function executeAssessment(){


        if(!target){


            setResult({

                status:"failed",

                error:"Target IP is required"

            });


            return;

        }



        setRunning(true);

        setResult(null);



        try{


            const response = await startAssessment(

                target,

                profile

            );



            setResult(response);



        }

        catch(error){


            setResult({

                status:"failed",

                error:error.message

            });


        }



        setRunning(false);


    }





    return (


        <div className="assessment-control">


            <h2>

                Launch Assessment

            </h2>



            <div>


                <label>

                    Target

                </label>


                <br />


                <input


                    type="text"


                    value={target}


                    onChange={

                        (event)=>

                        setTarget(
                            event.target.value
                        )

                    }


                    placeholder="192.168.0.159"


                />


            </div>





            <div>


                <label>

                    Scan Profile

                </label>


                <br />



                <select


                    value={profile}


                    onChange={

                        (event)=>

                        setProfile(
                            event.target.value
                        )

                    }


                >


                    <option value="Full">

                        Full Assessment

                    </option>



                    <option value="Network">

                        Network Assessment

                    </option>



                    <option value="Quick">

                        Quick Scan

                    </option>



                </select>


            </div>





            <br />





            <button


                onClick={executeAssessment}


                disabled={running}


            >


                {

                    running

                    ?

                    "ASSESSMENT RUNNING..."

                    :

                    "START ASSESSMENT"

                }


            </button>






            {

                result &&


                <div className="result-box">


                    <h3>

                        Assessment Result

                    </h3>



                    <pre>


                        {

                            JSON.stringify(

                                result,

                                null,

                                2

                            )

                        }


                    </pre>



                </div>


            }



        </div>


    );


}



export default AssessmentControl;