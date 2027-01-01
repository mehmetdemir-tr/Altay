#ifndef PCI_H
#define PCI_H

#include <stdint.h>

uint32_t pci_oku32(uint8_t bus, uint8_t slot, uint8_t func, uint8_t offset);
uint16_t pci_oku16(uint8_t bus, uint8_t slot, uint8_t func, uint8_t offset);
uint8_t  pci_oku8(uint8_t bus, uint8_t slot, uint8_t func, uint8_t offset);
void pci_yaz32(uint8_t bus, uint8_t slot, uint8_t func, uint8_t offset, uint32_t deger);
void pci_yaz16(uint8_t bus, uint8_t slot, uint8_t func, uint8_t offset, uint16_t deger);
int pci_bul(uint16_t vendor, uint16_t device, uint8_t* bus, uint8_t* slot, uint8_t* func);
void pci_bus_master_ac(uint8_t bus, uint8_t slot, uint8_t func);
uint32_t pci_bar0_oku(uint8_t bus, uint8_t slot, uint8_t func);
uint8_t pci_irq_oku(uint8_t bus, uint8_t slot, uint8_t func);

#endif
