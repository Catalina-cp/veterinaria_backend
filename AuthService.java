package com.veterinaria.dto;

import com.veterinaria.model.ItemFactura;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

@Data
public class FacturaRequest {
    private Long visitaId;
    private List<ItemRequest> items;

    @Data
    public static class ItemRequest {
        private ItemFactura.TipoItem tipoItem;
        private String descripcion;
        private BigDecimal precio;
        private Integer cantidad;
    }
}
