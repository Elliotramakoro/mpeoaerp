FROM tomcat:10-jdk17

ENV JAVA_OPTS="-Xmx256m -Xms128m -XX:MaxMetaspaceSize=96m"
ENV CATALINA_OPTS="-Xmx256m -Xms128m"

RUN rm -rf /usr/local/tomcat/webapps/*

COPY MpeoaERPSystem.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080

CMD ["catalina.sh", "run"]
