import azure.functions as func
import datetime
import json
import logging

app = func.FunctionApp()

@app.function_name("HttpTrigger")
@app.route(route="hello", auth_level=func.AuthLevel.ANONYMOUS)
def http_trigger(req: func.HttpRequest) -> func.HttpResponse:
    """HTTP triggered function that returns a greeting."""
    logging.info("HTTP trigger function received a request.")
    
    # Get query parameter
    name = req.params.get("name")
    
    # If name not in query, try request body
    if not name:
        try:
            req_body = req.get_json()
            name = req_body.get("name")
        except ValueError:
            pass
    
    # Build response
    if name:
        response_body = json.dumps({
            "message": f"Hello, {name}!",
            "timestamp": datetime.datetime.now().isoformat()
        })
        return func.HttpResponse(response_body, status_code=200, mimetype="application/json")
    else:
        response_body = json.dumps({
            "message": "Please provide a name in the query string (?name=YourName) or request body",
            "timestamp": datetime.datetime.now().isoformat()
        })
        return func.HttpResponse(response_body, status_code=400, mimetype="application/json")


# @app.function_name("ProcessMessage")
# @app.queue_trigger(arg_name="msg", queue_name="myqueue", connection="AzureWebJobsStorage")
# def process_queue_message(msg: func.InputStream) -> None:
#     """Process messages from a queue."""
#     logging.info(f"Processing queue message: {msg.read().decode('utf-8')}")
