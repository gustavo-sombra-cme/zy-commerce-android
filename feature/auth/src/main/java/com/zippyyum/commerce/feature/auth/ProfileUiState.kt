package com.zippyyum.commerce.feature.auth

data class ProfileUiState(
    val isLoading: Boolean = true,
    val userId: String? = null,
    val email: String? = null,
    val message: String? = null,
) {
    val hasProfile: Boolean = userId != null && email != null
}
