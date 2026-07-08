package com.zippyyum.commerce.feature.auth

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.zippyyum.commerce.core.common.AppError
import com.zippyyum.commerce.core.common.AppResult
import com.zippyyum.commerce.domain.auth.GetCurrentUserUseCase
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.flow.MutableSharedFlow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.SharedFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asSharedFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

@HiltViewModel
class ProfileViewModel @Inject constructor(
    private val getCurrentUser: GetCurrentUserUseCase,
) : ViewModel() {
    private val _uiState = MutableStateFlow(ProfileUiState())
    val uiState: StateFlow<ProfileUiState> = _uiState.asStateFlow()

    private val _effects = MutableSharedFlow<ProfileUiEffect>(replay = 1)
    val effects: SharedFlow<ProfileUiEffect> = _effects.asSharedFlow()

    init {
        loadProfile()
    }

    fun loadProfile() {
        if (_uiState.value.isLoading && _uiState.value.hasProfile) return

        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, message = null) }
            when (val result = getCurrentUser()) {
                is AppResult.Success -> _uiState.update {
                    it.copy(
                        isLoading = false,
                        userId = result.value.userId,
                        email = result.value.email,
                        message = null,
                    )
                }
                is AppResult.Failure -> handleFailure(result.error)
            }
        }
    }

    private suspend fun handleFailure(error: AppError) {
        when (error) {
            AppError.Unauthorized -> {
                _uiState.update {
                    it.copy(
                        isLoading = false,
                        userId = null,
                        email = null,
                        message = "Your session has expired. Sign in again.",
                    )
                }
                _effects.emit(ProfileUiEffect.NavigateToSignIn)
            }
            AppError.NetworkUnavailable -> _uiState.update {
                it.copy(isLoading = false, message = "Cannot reach ZY-Commerce right now.")
            }
            AppError.Forbidden -> _uiState.update {
                it.copy(isLoading = false, message = "This account cannot view profile details.")
            }
            AppError.NotFound,
            is AppError.Conflict,
            is AppError.Unknown,
            is AppError.Validation -> _uiState.update {
                it.copy(isLoading = false, message = "Profile could not be loaded. Try again.")
            }
        }
    }
}
