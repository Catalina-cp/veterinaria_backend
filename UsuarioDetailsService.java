package com.veterinaria.dto;

import com.veterinaria.model.Factura;
import com.veterinaria.model.ItemFactura;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Data
public class FacturaResponse {

    private Long id;
    private String numeroFactura;
    private LocalDateTime fechaEmision;
    private String nombreMascota;
    private String nombrePropietario;
    private String veterinario;
    private List<ItemResponse> items;
    private BigDecimal subtotal;
    private BigDecimal iva;
    private BigDecimal total;
    private String estado;

    @Data
    public static class ItemResponse {
        private String tipoItem;
        private String descripcion;
        private BigDecimal precio;
        private Integer cantidad;
        private BigDecimal subtotal;
    }

    public static FacturaResponse fromFactura(Factura factura) {
        FacturaResponse response = new FacturaResponse();
        response.setId(factura.getId());
        response.setNumeroFactura(factura.getNumeroFactura());
        response.setFechaEmision(factura.getFechaEmision());
        response.setNombreMascota(factura.getVisita().getNombreMascota());
        response.setNombrePropietario(factura.getVisita().getNombrePropietario());
        response.setVeterinario(factura.getVisita().getVeterinario());
        response.setSubtotal(factura.getSubtotal());
        response.setIva(factura.getIva());
        response.setTotal(factura.getTotal());
        response.setEstado(factura.getEstado().name());

        if (factura.getVisita().getItems() != null) {
            List<ItemResponse> items = factura.getVisita().getItems().stream()
                    .map(item -> {
                        ItemResponse ir = new ItemResponse();
                        ir.setTipoItem(item.getTipoItem().name());
                        ir.setDescripcion(item.getDescripcion());
                        ir.setPrecio(item.getPrecio());
                        ir.setCantidad(item.getCantidad());
                        ir.setSubtotal(item.getPrecio().multiply(BigDecimal.valueOf(item.getCantidad())));
                        return ir;
                    })
                    .collect(Collectors.toList());
            response.setItems(items);
        }

        return response;
    }
}
