package com.apex.payment_system.model;

import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.util.List;

@Entity
@Table(name = "transactions")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class TransactionEntity extends BaseEntity {

    @Column(name = "reference_id", unique = true, nullable = false)
    private String referenceId;

    @Column(name = "source_wallet_id")
    private java.util.UUID sourceWalletId; // Storing ID is often safer/faster than Object for logic

    @Column(name = "destination_wallet_id")
    private java.util.UUID destinationWalletId;

    @Column(nullable = false)
    private BigDecimal amount;

    @Column(nullable = false)
    private String currency;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private TransactionStatus status;

    @OneToMany(mappedBy = "transaction", cascade = CascadeType.ALL)
    private List<LedgerEntryEntity> entries;

    public enum TransactionStatus {
        PENDING, SUCCESS, FAILED
    }
}