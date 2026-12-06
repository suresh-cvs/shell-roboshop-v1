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

dnf module disable nginx -y &>> $logs_file
dnf module enable nginx:1.26 -y &>> $logs_file
dnf install nginx -y &>> $logs_file
validate $? "Installing Nginx"

systemctl enable nginx &>> $logs_file
systemctl start nginx &>> $logs_file
validate $? "Enable and Starting Nginx service"

rm -rf /usr/share/nginx/html/*
validate $? "Removing default Nginx html content"

curl -L -o /tmp/frontend.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/frontend-v4.zip
cd /usr/share/nginx/html &>> $logs_file
unzip /tmp/frontend.zip &>> $logs_file
validate $? "Downloading and Unzipping frontend zip file"

sed -i "s/DOMAIN_NAME/$domain_name/g" "$script_dir/roboshop.conf"
cp "$script_dir/roboshop.conf" /etc/nginx/default.d/roboshop.conf
validate $? "Copying roboshop config"

nginx -t &>> $logs_file
validate $? "Nginx configuration"

systemctl restart nginx
validate $? "Restarting Nginx service"

echo "$(timestamp) [INFO] Script Completed execution" | tee -a $logs_file