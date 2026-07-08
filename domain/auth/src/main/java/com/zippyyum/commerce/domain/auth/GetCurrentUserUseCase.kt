package com.zippyyum.commerce.domain.auth

import com.zippyyum.commerce.core.common.AppResult

class GetCurrentUserUseCase(
    private val authRepository: AuthRepository,
) {
    suspend operator fun invoke(): AppResult<CurrentUser> = authRepository.getCurrentUser()
}
