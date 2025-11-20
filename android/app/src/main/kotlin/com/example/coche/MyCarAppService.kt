package com.example.coche

import androidx.car.app.CarAppService
import androidx.car.app.Session
import androidx.car.app.validation.HostValidator

class MyCarAppService : CarAppService() {
    // Validador de host para permitir la conexión con Android Auto y el emulador
    override fun createHostValidator(): HostValidator {
        return HostValidator.ALLOW_ALL_HOSTS_VALIDATOR
    }

    // Crea una nueva sesión para cada conexión al coche
    override fun onCreateSession(): Session {
        return MyCarSession()
    }
}
