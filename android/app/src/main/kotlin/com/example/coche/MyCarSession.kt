package com.example.coche

import android.content.Intent
import androidx.car.app.Screen
import androidx.car.app.Session

class MyCarSession : Session() {
    // Define cuál será la primera pantalla que se muestre en el coche
    override fun onCreateScreen(intent: Intent): Screen {
        return MainCarScreen(carContext)
    }
}
