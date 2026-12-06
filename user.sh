#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
domain_name="devopssuresh.shop"
script_dir=$(dirname "$(realpath "$0")")

R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
echo "Run the script as root user, Please run the script as root user....."
exit 1
fi

mkdir -p $logs_folder

timestamp(){
    date "+%F %T"    
}

validate(){
    if [ $1 -ne 0 ]; then
    echo -e "$(timestamp) [ERROR] ${2}..${R}FAILED${N}" | tee -a $logs_file
    exit 1
    else
    echo -e "$(timestamp) [INFO] ${2}..${G}SUCCESS${N}" | tee -a $logs_file
    fi
}
echo "$(timestamp) [INFO] ====Script started execution====" | tee -a $logs_file

dnf module disable nodejs -y &>> $logs_file
dnf module enable nodejs:24 -y &>> $logs_file
dnf install nodejs -y &>> $logs_file
validate $? "Installing NodeJS Version $(node -v)"

id roboshop &>> $logs_file
if [ $? -ne 0 ]; then
useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
validate $? "Creating Roboshop system user"
else
echo -e "System User roboshop already exists..${Y}SKIPPING${N}"
fi

rm -rf /app
validate $? "Removing existing app directory"

mkdir  -p /app
validate $? "Creating app directory"

curl -L -o /tmp/user.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/user-v4.zip &>> $logs_file
validate $? "Downloading user zip file"

cd /app
unzip /tmp/user.zip &>> $logs_file
validate $? "Extracting user zip file"

npm install &>> $logs_file
validate $? "Installing NodeJS dependencies"

sed -i "s/DOMAIN_NAME/$domain_name/g" "$script_dir/user.service"
cp "$script_dir/user.service" /etc/systemd/system/user.service

systemctl daemon-reload &>> $logs_file
systemctl enable user &>> $logs_file
systemctl start user &>> $logs_file
validate $? "Enable and Starting user service"

systemctl restart user
validate $? "Restarting user service"

echo "$(timestamp) [INFO] ====Script Completed execution====" | tee -a $logs_file
echo "$curl http://localhost:8080/health"
echo "$domain_name"
echo "$script_dir"