Requirements:
Creates the users, and potentially groups and manages their group memberships
    My script make the users by using the premade create users loops, then i loop through and add each user into their group (lecture, tutor, student)

Create the directory structure sub-directories and files 
    My script acheives this by using the layout two skeleton bash script which creates that directory structure and files needed.

Sets the proper access controls on them
    As the partial access control matrix shows in Q.1 i created access controls to follow that. Where for cybr and grades file directories are setup with chmod and the group owner being lecturers. With some setfacl in grades to allow tutors necessary access. As for the submissions and assessments dirctories and file, I opted to run a for loop though all sub directories and set blanket access controls. Then going back and adding specific acls for tutors and lecturers. I dont think i did the assesment access controls properly (or to the best standard), because i dont think the -R flag for chown gave the sub directories and files the group lecturers and had to use setfacl again to make sure.