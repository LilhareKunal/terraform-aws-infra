// The main container block for a Declarative Jenkins Pipeline; everything lives inside this.
pipeline {

    // Tells Jenkins to run this pipeline on any available agent/node (your EC2/local Jenkins server).
    agent any

    // Defines input options the user can choose in the Jenkins UI when clicking "Build with Parameters".
    parameters {
        // Creates a dropdown menu named 'ENVIRONMENT' with options 'dev' (default) and 'prod'.
        choice(name: 'ENVIRONMENT', choices: ['dev', 'prod'], description: 'Target AWS environment')
        // Creates a dropdown menu named 'ACTION' to pick whether to only preview, apply, or destroy resources.
        choice(name: 'ACTION', choices: ['plan', 'apply', 'destroy'], description: 'Terraform action')
    }

    // Defines environment variables available to every stage in this pipeline.
    environment {
        // Dynamically builds the folder path (e.g., "environments/dev" or "environments/prod") using the selected parameter.
        TF_DIR = "environments/${params.ENVIRONMENT}"
    }

    // Container block that holds all the sequential stages (steps) of your pipeline.
    stages {

        // Stage 1: Downloads your code from GitHub.
        stage('Checkout') {
            // Defines the actual actions to run inside this stage.
            steps {
                // Pulls the exact repository and branch configured in this Jenkins job.
                checkout scm
            }
        }

        // Stage 2: Checks formatting, downloads Terraform providers, and verifies syntax.
        stage('Format & Validate') {
            // Defines the actions for this stage.
            steps {
                // Temporarily changes the working directory into "environments/dev" or "environments/prod".
                dir("${TF_DIR}") {
                    // Runs a multi-line Linux shell script (''' prevents Groovy from touching shell variables).
                    sh '''
                        # Checks if all .tf files from the repo root (../../) are formatted properly; fails if not.
                        terraform fmt -check -recursive ../../
                        # Initializes Terraform (downloads AWS provider, sets up S3 backend); -input=false prevents hanging prompts.
                        terraform init -input=false
                        # Checks if your Terraform syntax and variable references are valid without touching AWS.
                        terraform validate
                    '''
                }
            }
        }

        // Stage 3: Creates an execution plan showing what AWS resources will be created, changed, or deleted.
        stage('Terraform Plan') {
            // Defines the actions for this stage.
            steps {
                // Moves into the selected environment folder again.
                dir("${TF_DIR}") {
                    // Opens a 'script' block so we can use standard Groovy logic like if/else statements.
                    script {
                        // Checks if the user picked 'destroy' in the dropdown menu.
                        if (params.ACTION == 'destroy') {
                            // Generates a destruction plan using terraform.tfvars and saves it to a file named 'tfplan'.
                            sh 'terraform plan -destroy -var-file=terraform.tfvars -out=tfplan'
                        // Otherwise, runs for both 'plan' and 'apply' actions.
                        } else {
                            // Generates a create/update plan using terraform.tfvars and saves it to a file named 'tfplan'.
                            sh 'terraform plan -var-file=terraform.tfvars -out=tfplan'
                        }
                    }
                }
            }
        }

        // Stage 4: Pauses the pipeline and waits for a human to click Approve in Jenkins.
        stage('Manual Approval') {
            // Condition block that decides whether to run or skip this stage.
            when {
                // Only runs this stage if ACTION is NOT 'plan' (i.e., runs for 'apply' and 'destroy').
                expression { return params.ACTION != 'plan' }
            }
            // Defines the actions for this stage.
            steps {
                // Pauses execution and shows a popup with a custom button; .toUpperCase() turns 'dev' into 'DEV'.
                input message: "Approve ${params.ACTION.toUpperCase()} for [${params.ENVIRONMENT.toUpperCase()}]?", ok: 'Approve & Proceed'
            }
        }

        // Stage 5: Actually executes the saved plan against AWS.
        stage('Terraform Apply / Destroy') {
            // Condition block that decides whether to run or skip this stage.
            when {
                // Skips applying if the user only wanted a 'plan' preview.
                expression { return params.ACTION != 'plan' }
            }
            // Defines the actions for this stage.
            steps {
                // Moves into the selected environment folder.
                dir("${TF_DIR}") {
                    // Executes the exact 'tfplan' file created in Stage 3 without prompting (-input=false).
                    sh 'terraform apply -input=false tfplan'
                }
            }
        }
    }

    // Runs after all stages finish (whether they succeeded or failed).
    post {
        // Ensures this cleanup block runs every single time.
        always {
            // Remove sensitive plan file and clean workspace
            dir("${TF_DIR}") {
                // Force-deletes the 'tfplan' file (-f ignores errors if the file doesn't exist).
                sh 'rm -f tfplan'
            }
        }
    }
}