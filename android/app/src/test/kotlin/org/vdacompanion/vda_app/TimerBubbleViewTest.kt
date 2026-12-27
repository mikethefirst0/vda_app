package org.vdacompanion.vda_app

import android.app.Application
import android.view.View.MeasureSpec
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class TimerBubbleViewTest {
    private val app: Application = RuntimeEnvironment.getApplication()
    private fun bubble() = TimerBubbleView(app, {}, {}, {}, { _, _ -> })

    @Test
    fun desiredSizeAndMeasure() {
        val v = bubble()
        assertTrue(v.desiredSize() > 0)
        val spec = MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED)
        v.measure(spec, spec)
        assertEquals(v.desiredSize(), v.measuredWidth)
        assertEquals(v.desiredSize(), v.measuredHeight)
    }

    @Test
    fun updateClampsAndStopsCleanly() {
        val v = bubble()
        v.update(65_000, 180_000, true, 2)
        v.update(0, 180_000, true, 2)
        v.update(-10, 100, false, -1)
    }
}
