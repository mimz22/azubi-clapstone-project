import boto3
import json
import base64
import os
from datetime import datetime

#Clients
polly_client = boto3.client("polly")
s3_client = boto3.client("s3")

#Environment variables (via Terraform) 
AUDIO_BUCKET_NAME = os.environ.get("AUDIO_BUCKET_NAME", "mimz-audio-bucket")

def lambda_handler (event, context):
    try:
        print("Received event:", json.dumps(event)) #Log incoming request

        body = json.loads(event.get("body", "{}"))
        text = body.get("text", "Hello from AWS Polly!")
        voice = body.get("voice", "Joanna")
        rate = str(body.get("rate", "1.0"))
        pitch = str(body.get("pitch", "0"))

        print (f"Parsed input -> text: {text}, voice: {voice}, rate: {rate}, pitch: {pitch}")

        #Normalize rate
        try: 
            if rate.replace(".", "", 1).isdigit():
                rate = f"{float(rate) * 100:0f}%"
        except Exception:
            rate = "100%"
        print(f"Normalized rate: {rate}")

        #Normalize pitch
        if not pitch.endswith("%") and not pitch.startswith(("+", "-")):
            pitch = f"{pitch}%"
        print (f"Normalized pitch: {pitch}")

        #Build SSML
        ssml_text = f"<speak><prosody rate='{rate}' pitch='{pitch}'>{text}</prosody></speak>"

        #Call Polly to generate speech
        polly_response = polly_client.synthesize_speech(
            TextType="ssml",
            Text=ssml_text,
            VoiceId=voice,
            OutputFormat="mp3"
        )

        synthesized_audio = polly_response["AudioStream"].read()
        print("Polly synthesis complete, audio stream received")

        #Save audio file to s3 (timestamped)
        audio_file_key = f"tts-audio/{datetime.utcnow().isoformat()}.mp3"
        s3_client.put_object(
            Bucket=AUDIO_BUCKET_NAME,
            Key=audio_file_key,
            Body=synthesized_audio,
            ContentType="audio/mpeg"
        )
        print(f"Audio file saved to S3 bucket '{AUDIO_BUCKET_NAME}' with key '{audio_file_key}'")

        #Generate URL (1 hour expiry)
        presigned_url = s3_client.generate_presigned_url(
            "get_object",
            Params={"Bucket": AUDIO_BUCKET_NAME, "Key": audio_file_key},
            ExpiresIn=3600
        )          
        print(f"Generated presigned URL: {presigned_url}")

        #Base64 Encode Audio
        audio_file_base64 = base64.b64encode(synthesized_audio).decode("utf-8")
        print("Base64 encoding complete")

        #Success Response
        return {
            "statusCode": 200,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Methods": "OPTIONS,POST",
                "Access-Control-Allow-Headers": "Content-Type"
            }, 
            "body": json.dumps({
                "message": "Speech generated successfully",
                "s3_key": audio_file_key,
                "s3_presigned_url": presigned_url,
                "audio_file_base64": audio_file_base64
            })
        }

    except Exception as e:
        print(f"Error: {str(e)}")

        return {
            "statusCode": 500,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*",
                "Access-Control-Allow-Methods": "OPTIONS,POST",
                "Access-Control-Allow-Headers": "Content-Type"
            },
            "body": json.dumps({"error": str(e)})
        }