package com.zippyyum.commerce.domain.auth

import com.google.common.truth.Truth.assertThat
import com.zippyyum.commerce.core.common.AppResult
import java.time.Instant
import kotlinx.coroutines.test.runTest
import org.junit.Test

class GetCurrentUserUseCaseTest {
    @Test
    fun `invoke returns current user from repository`() = runTest {
        val repository = RecordingAuthRepository()
        val useCase = GetCurrentUserUseCase(repository)

        val result = useCase()

        assertThat(repository.wasCalled).isTrue()
        assertThat(result).isEqualTo(AppResult.Success(CurrentUser(userId = "user-1", email = "user@example.com")))
    }

    private class RecordingAuthRepository : AuthRepository {
        var wasCalled = false

        override suspend fun register(email: String, password: String): AppResult<RegisteredUser> {
            error("Not used in this test")
        }

        override suspend fun login(email: String, password: String): AppResult<UserSession> {
            error("Not used in this test")
        }

        override suspend fun getCurrentUser(): AppResult<CurrentUser> {
            wasCalled = true
            return AppResult.Success(CurrentUser(userId = "user-1", email = "user@example.com"))
        }

        override suspend fun getActiveSession(): UserSession? = UserSession(
            userId = "user-1",
            email = "user@example.com",
            accessToken = "token-1",
            tokenType = "Bearer",
            expiresAt = Instant.parse("2030-01-01T00:00:00Z"),
        )

        override suspend fun clearSession() = Unit
    }
}
