FROM node:18-alpine

WORKDIR /app

COPY package.json ./
RUN npm install --omit=optional

COPY eslintrc.js index.js ./

CMD ["npx", "eslint", ".", "--ext", ".js", "--config", "eslintrc.js", "--max-warnings=0"]