# Student Budget Calculator

A small budget tool for college students. You enter your monthly budget and everything you have to pay, and the program shows how much is left for fun, savings and emergencies.

The calculator is written in C. It runs inside a Docker container, it can run as a Job in Kubernetes, it is tested automatically by GitHub Actions, and it has a small website.

## The main idea 

Many students get a fixed amount of money each month and run out before the month ends. This program first takes away the things you must pay (insurance, phone, utilities, groceries), and then splits what is left, so you know how much you can spend without having no money left.

## How it works

1. All necessities are added up.
2. Money left = budget - necessities.
3. If the necessities are higher than the budget, the program says how much is missing and stops.
4. Otherwise the money left is split into:
   - Wants (shopping, activities, socials): 50%
   - Savings: 30%
   - Emergency money: 20%

Example: budget 900, necessities 140 + 25 + 85 + 120 = 370.

| | Amount |
|---|---|
| Money left | 530.00 |
| Wants | 265.00 |
| Savings | 159.00 |
| Emergency | 106.00 |

The program ends with exit code 0 when it works, 1 when an input is wrong (for example a letter instead of a number), and 2 when the necessities are higher than the budget.

##  The files

| File | What it does |
|---|---|
| budget.c | The calculator in C |
| Dockerfile | Builds a small Docker image with the program |
| test.sh | Tests the Docker image |
| Job.yaml | Kubernetes Job that runs the calculator once |
| Job-bad.yaml | A Job that fails on purpose (wrong input) |
| CronJob.yaml | Kubernetes CronJob that runs the calculator every minute |
| server.py | Small web server that runs the Docker image |
| index.html | The website |
| test-web.sh | Tests the website |
| .github/workflows/ci.yml | GitHub Actions pipeline for the image and Kubernetes |
| .github/workflows/ci-website.yml | GitHub Actions pipeline for the website |
| .gitignore | Keeps the compiled program out of Git |

## How to run it 

### 1. The C program

The first number is the budget. All numbers after it are necessities, as many as you like.

    gcc -o budget budget.c
    ./budget 900 140 25 85 120

### 2. Docker

The image is very small because it only contains the program (built in a first stage, copied to an empty "scratch" image) and it does not run as root.

    docker build -t budget:1.0 .
    docker run --rm budget:1.0 900 140 25 85 120
    docker run --rm budget:1.0 abc 2

### 3. Tests

    sh test.sh

### 4. Kubernetes (with Minikube)

budget-bad-job is supposed to show Failed, because "abc" is not a number.

    minikube start
    minikube image load budget:1.0
    kubectl apply -f Job.yaml
    kubectl logs job/budget-job
    kubectl apply -f Job-bad.yaml
    kubectl get jobs
    kubectl apply -f CronJob.yaml
    kubectl create job budget-manual --from=cronjob/budget-cron
    kubectl delete -f Job.yaml -f Job-bad.yaml -f CronJob.yaml

### 5. Website

Start the server, then open http://localhost:8000. Enter the budget, add necessities with the + button, and click Calculate.

    python3 server.py

To test the website, keep the server running in one terminal and run this in a second one:

    sh test-web.sh

## Tests

test.sh runs the Docker image with different inputs and checks the answer or the error message:

- normal case (wants, savings and emergency)
- no necessities
- necessities equal to the budget (nothing left)
- necessities higher than the budget
- budget is a letter instead of a number
- a negative necessity
- no arguments at all
- one extra case with a rent of 400

test-web.sh checks the same things through the website with curl, plus that the home page loads.

## GitHub Actions

ci.yml has four jobs: lint (checks the Dockerfile), build-and-test (builds the image and runs test.sh), kubernetes-test (runs the Jobs in Minikube) and publish (pushes the image to GitHub Packages, only from main). ci-website.yml starts the server and runs test-web.sh.

## What I learned
From this project, I learned that I should really attend all my lectures because I got stuck a lot and made a lot of unnecessary mistake that made me use AI a lot, and I shouldn't have used AI that much. And I'm really, really sorry, but I know I used AI a lot because I was stuck a lot of times. I tried to do it on myself in the beginning, but then I kept getting error and error and error. And also I kind of did my project last minute because of all the exam I had. And I kept losing time on error, and I tried to submit it and do something honestly. And I'm so sorry I pushed this project. I'm so sorry I didn't go on all my lectures. I'm so sorry. This website is good, but I wanted to make it look prettier. And I just learned to go to all my classes because I know some. I called my friend, they told me, oh, they did this in the tutorial, they did this, and I was like, I should just went to the classes, and it just taught me how I should go to all my classes and listen in class, and also to not give up when it's difficult, because it was really hard and I keep getting a lot of error and get frustrated, but everything is fixable.Learned a lot from this project because now I know how to use Claude better. I know how to better use Docker and Kubernetes because I learned the theory for the exams. But then now I more understand it in a deeper level.

