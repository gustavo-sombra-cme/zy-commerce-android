package com.zippyyum.commerce.feature.auth

import com.google.common.truth.Truth.assertThat
import com.zippyyum.commerce.core.common.AppError
import com.zippyyum.commerce.core.common.AppResult
import com.zippyyum.commerce.domain.auth.AuthRepository
import com.zippyyum.commerce.domain.auth.CurrentUser
import com.zippyyum.commerce.domain.auth.GetCurrentUserUseCase
import com.zippyyum.commerce.domain.auth.RegisteredUser
import com.zippyyum.commerce.domain.auth.UserSession
import java.time.Instant
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.async
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.StandardTestDispatcher
import kotlinx.coroutines.test.resetMain
import kotlinx.coroutines.test.runTest
import kotlinx.coroutines.test.setMain
import org.junit.After
import org.junit.Before
import org.junit.Test

@OptIn(ExperimentalCoroutinesApi::class)
class ProfileViewModelTest {
    private val dispatcher = StandardTestDispatcher()

    @Before
    fun setUp() {
        Dispatchers.setMain(dispatcher)
    }

    @After
    fun tearDown() {
        Dispatchers.resetMain()
    }

    @Test
    fun `init loads current profile`() = runTest(dispatcher) {
        val viewModel = ProfileViewModel(
            GetCurrentUserUseCase(
                FakeAuthRepository(
                    result = AppResult.Success(CurrentUser(userId = "user-1", email = "user@example.com")),
                ),
            ),
        )

        dispatcher.scheduler.advanceUntilIdle()

        with(viewModel.uiState.value) {
            assertThat(isLoading).isFalse()
            assertThat(userId).isEqualTo("user-1")
            assertThat(email).isEqualTo("user@example.com")
            assertThat(message).isNull()
        }
    }

    @Test
    fun `init emits sign in navigation for unauthorized profile`() = runTest(dispatcher) {
        val viewModel = ProfileViewModel(
            GetCurrentUserUseCase(FakeAuthRepository(result = AppResult.Failure(AppError.Unauthorized))),
        )
        val effect = async { viewModel.effects.first() }

        dispatcher.scheduler.advanceUntilIdle()

        assertThat(viewModel.uiState.value.message).isEqualTo("Your session has expired. Sign in again.")
        assertThat(effect.await()).isEqualTo(ProfileUiEffect.NavigateToSignIn)
    }

    @Test
    fun `retry reloads profile after retryable error`() = runTest(dispatcher) {
        val repository = FakeAuthRepository(
            result = AppResult.Failure(AppError.NetworkUnavailable),
            retryResult = AppResult.Success(CurrentUser(userId = "user-2", email = "retry@example.com")),
        )
        val viewModel = ProfileViewModel(GetCurrentUserUseCase(repository))
        dispatcher.scheduler.advanceUntilIdle()

        viewModel.loadProfile()
        dispatcher.scheduler.advanceUntilIdle()

        with(viewModel.uiState.value) {
            assertThat(isLoading).isFalse()
            assertThat(userId).isEqualTo("user-2")
            assertThat(email).isEqualTo("retry@example.com")
            assertThat(message).isNull()
        }
    }

    private class FakeAuthRepository(
        private val result: AppResult<CurrentUser>,
        private val retryResult: AppResult<CurrentUser> = result,
    ) : AuthRepository {
        private var callCount = 0

        override suspend fun register(email: String, password: String): AppResult<RegisteredUser> {
            error("Not used in this test")
        }

        override suspend fun login(email: String, password: String): AppResult<UserSession> {
            error("Not used in this test")
        }

        override suspend fun getCurrentUser(): AppResult<CurrentUser> {
            callCount += 1
            return if (callCount == 1) result else retryResult
        }

        override suspend fun getActiveSession(): UserSession? = UserSession(
            userId = "user-1",
            email = "user@example.com",
            accessToken = "jwt-token",
            tokenType = "Bearer",
            expiresAt = Instant.parse("2030-01-01T00:00:00Z"),
        )

        override suspend fun clearSession() = Unit
    }
}
