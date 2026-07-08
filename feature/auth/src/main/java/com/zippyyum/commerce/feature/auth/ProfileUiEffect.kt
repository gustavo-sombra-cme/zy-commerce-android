package com.zippyyum.commerce.feature.auth

sealed interface ProfileUiEffect {
    data object NavigateToSignIn : ProfileUiEffect
}
