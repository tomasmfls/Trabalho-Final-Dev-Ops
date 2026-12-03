// Cria o usuario administrador na primeira inicializacao
import jenkins.model.*
import hudson.security.*

def jenkins = Jenkins.get()
def senha = System.getenv("JENKINS_ADMIN_SENHA")

def realm = new HudsonPrivateSecurityRealm(false)
if (realm.getUser("tomas") == null) {
    def u = realm.createAccount("tomas", senha)
    u.setFullName("Tomas Flores")
}
jenkins.setSecurityRealm(realm)

def estrategia = new FullControlOnceLoggedInAuthorizationStrategy()
estrategia.setAllowAnonymousRead(false)
jenkins.setAuthorizationStrategy(estrategia)
jenkins.save()
