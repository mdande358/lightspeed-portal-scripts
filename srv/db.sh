#!/bin/bash
set -ex
DB_USER="netpapusr"
DB_PASSWORD="NE#\$P^sW0rd"
DB_HOST="localhost"
date_format=`date +'%Y-%m-%d-%H%Mhrs'`
db_dir="/data/95.217.151.170"
log_file="/var/log/s3"
#s3_bucket="s3://rafikihost/hetzner/"
email_notification_list="mwitidenis4@gmail.com"

# Current dates
month=`date +%m`
year=`date +%Y`
day=`date +%d`

# Yesterday dates
#old files
year_less=$(date +%Y -d '1 day ago')
month_less=$(date +%m -d '1 day ago')
date_less=$(date +%d -d '1 day ago')

# Define s3 bucket
s3_bucket="s3://netpapbackups/databases/$year/$month/$day/"

# create log file
if [ ! -e $log_file ]; then
touch $log_file
fi

# truncate log file
truncate -s 0 $log_file

# Create database backups dir
if [ ! -d $db_dir ]; then
mkdir -p $db_dir
fi

# Get a list of all databases -- Except mysql and schema dbs

#databases=$(mysql -u $DB_USER -h $DB_HOST -p$DB_PASSWORD -e "SHOW DATABASES;" | tr -d "| " | grep -v Database)
databases=`mariadb -u $DB_USER -h $DB_HOST  -p$DB_PASSWORD -e "SHOW DATABASES;" | tr -d "| " | grep -v Database |grep -v sys | grep -v performance_schema|grep -v information_schema`

# Dump all databases
# Dump all databases

#for db in netpaplive netpapmaster; do
for db in $databases; do
	echo "Dumping database: $db"
	mysqldump --single-transaction --quick -u $DB_USER -h $DB_HOST -p$DB_PASSWORD $db > $db_dir/$db-$date_format.sql
	# Generate compressed file of backup dir
	echo "Compressing databases before upload.."
	gzip $db_dir/$db-$date_format.sql

        # Copy compressed file to s3
	echo "Backing up databases to s3.."
	aws s3 --endpoint=https://fra1.digitaloceanspaces.com  cp $db_dir/$db-$date_format.sql.gz ${s3_bucket} | tee -a $log_file
	# Send email when successful - Optional
	# Uncomment this section if you don't need email notification upon completion
	if [[ $? -eq '0' ]]; then
	echo "Backup successful"
        #rm -rf $db_dir
        #echo "" > /tmp/success
        #echo "DB backups to s3 successful" >> /tmp/success
        #echo "" >> /tmp/success
        #/usr/local/bin/aws s3 ls ${s3_bucket} | tee -a /tmp/success
        #for e in $email_notification_list;do
        #mail -s "New Database backups to s3-netpapold" $e < /tmp/success
        #done
	# Delete 1 day old files
        #if [[ $? -eq 0 ]]; then
        #  /usr/local/bin/aws --endpoint=https://fra1.digitaloceanspaces.com s3 rm ${s3dirless}/$db-$date_less-${month_less}-${year_less}.sql
        #fi
	fi
done

