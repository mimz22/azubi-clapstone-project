variable "s3_audio_bucket" {
    type = string
    description = "The S3 bucket name used to store synthesized audio files"
    dedfault = "mimz-audio-bucket"
}

variable "environment" {
    type = string 
    description = "The environment name for tagging resources"
    default = "dev"
}