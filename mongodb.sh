#!/bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
echo "Run the script as root user, Please run the script as root user....."
exit 1
fi

mkdir -p $logs_folder

echo "Script started execution at: $(date +"%F %T")" &>> $logs_file

validate(){
    if [ $1 -ne 0 ]; then
    echo -e "${2}..${R}FAILED${N}" | tee -a $logs_file
    exit 1
    else
    echo -e "${2}..${G}SUCCESS${N}" | tee -a $logs_file
    fi
}

cp mongo.repo /etc/yum.repos.d/mongo.repo
validate $? "Adding MongoDB repo"

dnf install mongodb-org -y &>> $logs_file
validate $? "Installing MongoDB"

systemctl enable mongod &>> $logs_file
systemctl start mongod &>> $logs_file
validate $? "Enable and Starting MongoDB"

sed -i 's/127.0.0.1/0.0.0.0/' /etc/mongod.conf
validate $? "Updating Remote connection in MongoDB config file"

systemctl restart mongod &>> $logs_file
validate $? "Restarting MongoDB service"



