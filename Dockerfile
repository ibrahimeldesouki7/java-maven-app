FROM openjdk:8-jre-alpine
EXPOSE 8080
COPY /var/jenkins_home/workspace/java-maven-app_jenkins-job/target/java-maven-app-*.jar /usr/app/
WORKDIR /usr/app
ENTRYPOINT ["java", "-jar", "java-maven-app-*.jar"]
