package com.example.coche

import androidx.car.app.CarContext
import androidx.car.app.Screen
import androidx.car.app.model.Action
import androidx.car.app.model.Pane
import androidx.car.app.model.PaneTemplate
import androidx.car.app.model.Row
import androidx.car.app.model.Template

class MainCarScreen(carContext: CarContext) : Screen(carContext) {
    // Este método construye la interfaz que se verá en la pantalla del coche
    override fun onGetTemplate(): Template {
        val row = Row.Builder()
            .setTitle("¡Hola Android Auto!")
            .addText("Mi app de Flutter ya está aquí.")
            .build()

        val pane = Pane.Builder().addRow(row).build()

        return PaneTemplate.Builder(pane)
            .setHeaderAction(Action.APP_ICON) // Muestra el icono de la app
            .setTitle("Mi App Flutter")
            .build()
    }
}
