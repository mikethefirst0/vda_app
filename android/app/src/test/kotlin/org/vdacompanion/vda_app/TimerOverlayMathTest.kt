package org.vdacompanion.vda_app

import org.junit.Assert.assertEquals
import org.junit.Test

class TimerOverlayMathTest {
    @Test
    fun inBoundsPointIsUnchanged() {
        assertEquals(OverlayPoint(50, 40), clampOverlayPosition(50, 40, 72, 400, 800))
    }

    @Test
    fun negativeCoordinatesClampToZero() {
        assertEquals(OverlayPoint(0, 0), clampOverlayPosition(-30, -5, 72, 400, 800))
    }

    @Test
    fun beyondRightBottomClampsToMaxEdge() {
        assertEquals(OverlayPoint(328, 728), clampOverlayPosition(1000, 2000, 72, 400, 800))
    }

    @Test
    fun exactMaxEdgeIsUnchanged() {
        assertEquals(OverlayPoint(328, 728), clampOverlayPosition(328, 728, 72, 400, 800))
    }

    @Test
    fun bubbleLargerThanScreenPinsToOrigin() {
        assertEquals(OverlayPoint(0, 0), clampOverlayPosition(20, 30, 100, 60, 50))
    }
}
