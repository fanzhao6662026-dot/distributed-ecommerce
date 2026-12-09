package com.example.ecommerce.controller;

import org.springframework.web.bind.annotation.*;
import org.springframework.http.MediaType;

@RestController
@RequestMapping("/products")
public class ProductController {

    // 这个接口用来展示一个真实的商品添加页面
    @GetMapping(value = "/page", produces = MediaType.TEXT_HTML_VALUE)
    public String showProductPage() {
        return "<html><head><meta charset='UTF-8'><title>E-Commerce Admin</title></head>" +
                "<body style='font-family: Arial; text-align: center; margin-top: 50px; background-color: #f4f4f4;'>" +
                "<h1>🛒 E-Commerce Platform</h1>" +
                "<div style='background: white; padding: 30px; border-radius: 10px; width: 400px; margin: 0 auto; box-shadow: 0px 4px 8px rgba(0,0,0,0.1);'>" +
                "<h2>📦 Add New Product</h2>" +
                "<input id='pName' type='text' placeholder='Product Name (e.g. iPhone)' style='width: 80%; padding: 10px; margin-bottom: 10px;'><br>" +
                "<input id='pPrice' type='number' placeholder='Price' style='width: 80%; padding: 10px; margin-bottom: 10px;'><br>" +
                "<button onclick=\"addProduct()\" style='padding: 10px 20px; background: blue; color: white; border: none; border-radius: 5px; cursor: pointer;'>Add Product</button>" +
                "<hr style='margin: 20px 0;'>" +
                "<h2>🛍️ Place Order</h2>" +
                "<button onclick=\"window.location.href='/orders/101'\" style='padding: 10px 20px; background: green; color: white; border: none; border-radius: 5px; cursor: pointer;'>Buy iPhone (Place Order)</button>" +
                "</div>" +
                "<script>" +
                "function addProduct() {" +
                "  var name = document.getElementById('pName').value;" +
                "  var price = document.getElementById('pPrice').value;" +
                "  fetch('/products', {" +
                "    method: 'POST'," +
                "    headers: {'Content-Type': 'application/json'}," +
                "    body: JSON.stringify({name: name, price: price, stock: 10})" +
                "  }).then(r => r.text()).then(data => alert('Product Added! ' + data));" +
                "}" +
                "</script>" +
                "</body></html>";
    }
}