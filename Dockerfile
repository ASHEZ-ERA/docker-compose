# BAse image for theract app
From node:20-alpine


# create a user with permisiion to run this app
# -S -> create a system user
# -G -> add the user to a group

#done to avoid running the app as root
# if the app is run as root, any vulnerability in the app can be exploited to gain access to the host system
# it is a good practice to run the app as a non-root user

RUN addgroup app && adduser -S -G app app

#set the user to run the app
USER app

# set the working directory
WORKDIR /app

# copy package.json and package-lock.json to the working directory
# this is done before copying the entire app to take advantage of Docker's caching mechanism
# if the package.json and package-lock.json files have not changed, Docker will use the cached layer for the npm install step, which can speed up the build process
COPY package*.json ./

# sometimes the ownership of the files in the working directory can be set to root, which can cause permission issues when running the app as a non-root user 
# thus the app cant access the files and throws an error -> "Error: EACCES: permission denied, open 'package.json'"
# to avoid this, we can change the ownership of the files to the app user
USER root

# change the ownership of the files to the app user
# chown -R <user>:<group> <directory>
RUN chown -R app:app /app 

# change the user back to app
USER app

# install the dependencies
RUN npm install

# copy the entire app to the working directory
COPY . .

# expose the port that the app will run on
EXPOSE 5173

# start the app
CMD ["npm", "run", "dev"]

