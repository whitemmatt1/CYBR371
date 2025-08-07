#!/bin/bash

# Check if the script is run as root
if [[ $EUID -ne 0 ]]; then
	echo "ERROR: This script must be run as root (or with sudo privileges)." >&2
	exit 1
fi

# Variables
COURSE_CODE="cybr371"
NUM_STUDENTS=112
ASSESSMENTS=("lab1" "lab2" "lab3" "lab4" "lab5" "assignment1" "assignment2" "midterm" "final")
LECTURERS=("arman" "lisa")

# Base course directory
COURSE_DIR="/courses/$COURSE_CODE"

# Adding lecturers to tutor group
for lecturer in "${LECTURERS[@]}"; do 
	usermod -aG tutors "$lecturer"
done

echo "applying permissions"

# Loop over every students submission folder
# Make the student the owner of their folder
# Allow tutors and lecturers to read that folder
# 750 allows students to have full access and 5 allows 
# tutors and lecturers to read and enter their folders
for i in $(seq -w 1 $NUM_STUDENTS); do
	STUDENT="student$i"
	STUDENT_SUBMISSION_DIR="$COURSE_DIR/submissions/$STUDENT"

	for assess in "${ASSESSMENTS[@]}"; do
		A_SUB="$STUDENT_SUBMISSION_DIR/$assess"
		mkdir -p "$A_SUB"
			
		# check dir exist
		if [[ ! -d "$A_SUB" ]]; then
			echo "Warning $A_SUB does not exist"
			continue
		fi
		
		chown "$STUDENT:tutors" "$A_SUB"
		chmod 750 "$A_SUB"
		chmod g+s "$A_SUB"

		setfacl -d -m g:tutors:rx "$A_SUB"
	done
done

echo "permissions applied"
