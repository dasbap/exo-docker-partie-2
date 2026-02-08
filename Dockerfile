FROM node:18-alpine
WORKDIR /usr/src/app

# copy package and install before app files to leverage caching
COPY package.json .
RUN npm install --production

COPY . .

EXPOSE 3000
CMD [ "npm", "start" ]
