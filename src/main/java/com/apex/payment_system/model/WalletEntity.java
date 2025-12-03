package com.apex.payment_system.model;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;


@Entity
@Table(
    name = "wallets",
    uniqueConstraints = {
        @UniqueConstraint(
            name = "uk_user_currency", 
            columnNames = {"user_id", "currency"}
        )
    }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class WalletEntity extends BaseEntity {

    // Relationship: Many Wallets belong to One User
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false) 
    private UserEntity user;

    @Column(nullable = false, length = 3)
    private String currency; // USD, EUR, INR

    @Column(name = "current_balance", nullable = false)
    private BigDecimal balance;

    // OPTIMISTIC LOCKING
    // Hibernate automatically increments this number on every update.
    @Version
    private Long version;
}