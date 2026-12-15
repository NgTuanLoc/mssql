# AdventureWorks2025 — table relationships

Generated from the database's foreign keys: 68 business tables (the `dbo` housekeeping tables are left out), 90 relationships.

Read `A ||--o{ B : "Col"` as: one row in **A** has many rows in **B**; **B.Col** is the foreign key pointing at **A**.

## Overview: foreign keys between schemas

```mermaid
flowchart LR
    HumanResources -.->|5 inside| HumanResources
    HumanResources -->|1 FK| Person
    Person -.->|13 inside| Person
    Person -->|1 FK| Sales
    Production -->|1 FK| HumanResources
    Production -.->|27 inside| Production
    Purchasing -->|1 FK| HumanResources
    Purchasing -->|1 FK| Person
    Purchasing -->|3 FK| Production
    Purchasing -.->|4 inside| Purchasing
    Sales -->|1 FK| HumanResources
    Sales -->|8 FK| Person
    Sales -->|2 FK| Production
    Sales -->|1 FK| Purchasing
    Sales -.->|21 inside| Sales
```

Arrows point from the table holding the foreign key to the table it references.

## HumanResources (6 tables)

Tables from other schemas shown for context: `Person.Person`, `Production.Document`, `Purchasing.PurchaseOrderHeader`, `Sales.SalesPerson`.

```mermaid
erDiagram
    Person ||--o{ Employee : "BusinessEntityID"
    Department ||--o{ EmployeeDepartmentHistory : "DepartmentID"
    Employee ||--o{ EmployeeDepartmentHistory : "BusinessEntityID"
    Shift ||--o{ EmployeeDepartmentHistory : "ShiftID"
    Employee ||--o{ EmployeePayHistory : "BusinessEntityID"
    Employee ||--o{ JobCandidate : "BusinessEntityID"
    Employee ||--o{ Document : "Owner"
    Employee ||--o{ PurchaseOrderHeader : "EmployeeID"
    Employee ||--o{ SalesPerson : "BusinessEntityID"
```

## Person (13 tables)

Tables from other schemas shown for context: `HumanResources.Employee`, `Purchasing.Vendor`, `Sales.CountryRegionCurrency`, `Sales.Customer`, `Sales.PersonCreditCard`, `Sales.SalesOrderHeader`, `Sales.SalesTaxRate`, `Sales.SalesTerritory`, `Sales.Store`.

```mermaid
erDiagram
    Person ||--o{ Employee : "BusinessEntityID"
    StateProvince ||--o{ Address : "StateProvinceID"
    Address ||--o{ BusinessEntityAddress : "AddressID"
    AddressType ||--o{ BusinessEntityAddress : "AddressTypeID"
    BusinessEntity ||--o{ BusinessEntityAddress : "BusinessEntityID"
    BusinessEntity ||--o{ BusinessEntityContact : "BusinessEntityID"
    ContactType ||--o{ BusinessEntityContact : "ContactTypeID"
    Person ||--o{ BusinessEntityContact : "PersonID"
    Person ||--o{ EmailAddress : "BusinessEntityID"
    Person ||--o{ Password : "BusinessEntityID"
    BusinessEntity ||--o{ Person : "BusinessEntityID"
    Person ||--o{ PersonPhone : "BusinessEntityID"
    PhoneNumberType ||--o{ PersonPhone : "PhoneNumberTypeID"
    CountryRegion ||--o{ StateProvince : "CountryRegionCode"
    SalesTerritory ||--o{ StateProvince : "TerritoryID"
    BusinessEntity ||--o{ Vendor : "BusinessEntityID"
    CountryRegion ||--o{ CountryRegionCurrency : "CountryRegionCode"
    Person ||--o{ Customer : "PersonID"
    Person ||--o{ PersonCreditCard : "BusinessEntityID"
    Address ||--o{ SalesOrderHeader : "BillToAddressID"
    Address ||--o{ SalesOrderHeader : "ShipToAddressID"
    StateProvince ||--o{ SalesTaxRate : "StateProvinceID"
    CountryRegion ||--o{ SalesTerritory : "CountryRegionCode"
    BusinessEntity ||--o{ Store : "BusinessEntityID"
```

## Production (25 tables)

Tables from other schemas shown for context: `HumanResources.Employee`, `Purchasing.ProductVendor`, `Purchasing.PurchaseOrderDetail`, `Sales.ShoppingCartItem`, `Sales.SpecialOfferProduct`.

```mermaid
erDiagram
    TransactionHistoryArchive
    Product ||--o{ BillOfMaterials : "ProductAssemblyID"
    Product ||--o{ BillOfMaterials : "ComponentID"
    UnitMeasure ||--o{ BillOfMaterials : "UnitMeasureCode"
    Employee ||--o{ Document : "Owner"
    ProductModel ||--o{ Product : "ProductModelID"
    ProductSubcategory ||--o{ Product : "ProductSubcategoryID"
    UnitMeasure ||--o{ Product : "SizeUnitMeasureCode"
    UnitMeasure ||--o{ Product : "WeightUnitMeasureCode"
    Product ||--o{ ProductCostHistory : "ProductID"
    Document ||--o{ ProductDocument : "DocumentNode"
    Product ||--o{ ProductDocument : "ProductID"
    Location ||--o{ ProductInventory : "LocationID"
    Product ||--o{ ProductInventory : "ProductID"
    Product ||--o{ ProductListPriceHistory : "ProductID"
    Illustration ||--o{ ProductModelIllustration : "IllustrationID"
    ProductModel ||--o{ ProductModelIllustration : "ProductModelID"
    Culture ||--o{ ProductModelProductDescriptionCulture : "CultureID"
    ProductDescription ||--o{ ProductModelProductDescriptionCulture : "ProductDescriptionID"
    ProductModel ||--o{ ProductModelProductDescriptionCulture : "ProductModelID"
    Product ||--o{ ProductProductPhoto : "ProductID"
    ProductPhoto ||--o{ ProductProductPhoto : "ProductPhotoID"
    Product ||--o{ ProductReview : "ProductID"
    ProductCategory ||--o{ ProductSubcategory : "ProductCategoryID"
    Product ||--o{ TransactionHistory : "ProductID"
    Product ||--o{ WorkOrder : "ProductID"
    ScrapReason ||--o{ WorkOrder : "ScrapReasonID"
    Location ||--o{ WorkOrderRouting : "LocationID"
    WorkOrder ||--o{ WorkOrderRouting : "WorkOrderID"
    Product ||--o{ ProductVendor : "ProductID"
    UnitMeasure ||--o{ ProductVendor : "UnitMeasureCode"
    Product ||--o{ PurchaseOrderDetail : "ProductID"
    Product ||--o{ ShoppingCartItem : "ProductID"
    Product ||--o{ SpecialOfferProduct : "ProductID"
```

## Purchasing (5 tables)

Tables from other schemas shown for context: `HumanResources.Employee`, `Person.BusinessEntity`, `Production.Product`, `Production.UnitMeasure`, `Sales.SalesOrderHeader`.

```mermaid
erDiagram
    Product ||--o{ ProductVendor : "ProductID"
    UnitMeasure ||--o{ ProductVendor : "UnitMeasureCode"
    Vendor ||--o{ ProductVendor : "BusinessEntityID"
    Product ||--o{ PurchaseOrderDetail : "ProductID"
    PurchaseOrderHeader ||--o{ PurchaseOrderDetail : "PurchaseOrderID"
    Employee ||--o{ PurchaseOrderHeader : "EmployeeID"
    ShipMethod ||--o{ PurchaseOrderHeader : "ShipMethodID"
    Vendor ||--o{ PurchaseOrderHeader : "VendorID"
    BusinessEntity ||--o{ Vendor : "BusinessEntityID"
    ShipMethod ||--o{ SalesOrderHeader : "ShipMethodID"
```

## Sales (19 tables)

Tables from other schemas shown for context: `HumanResources.Employee`, `Person.Address`, `Person.BusinessEntity`, `Person.CountryRegion`, `Person.Person`, `Person.StateProvince`, `Production.Product`, `Purchasing.ShipMethod`.

```mermaid
erDiagram
    SalesTerritory ||--o{ StateProvince : "TerritoryID"
    CountryRegion ||--o{ CountryRegionCurrency : "CountryRegionCode"
    Currency ||--o{ CountryRegionCurrency : "CurrencyCode"
    Currency ||--o{ CurrencyRate : "FromCurrencyCode"
    Currency ||--o{ CurrencyRate : "ToCurrencyCode"
    Person ||--o{ Customer : "PersonID"
    SalesTerritory ||--o{ Customer : "TerritoryID"
    Store ||--o{ Customer : "StoreID"
    Person ||--o{ PersonCreditCard : "BusinessEntityID"
    CreditCard ||--o{ PersonCreditCard : "CreditCardID"
    SalesOrderHeader ||--o{ SalesOrderDetail : "SalesOrderID"
    SpecialOfferProduct ||--o{ SalesOrderDetail : "SpecialOfferID,ProductID"
    Address ||--o{ SalesOrderHeader : "BillToAddressID"
    Address ||--o{ SalesOrderHeader : "ShipToAddressID"
    ShipMethod ||--o{ SalesOrderHeader : "ShipMethodID"
    CreditCard ||--o{ SalesOrderHeader : "CreditCardID"
    CurrencyRate ||--o{ SalesOrderHeader : "CurrencyRateID"
    Customer ||--o{ SalesOrderHeader : "CustomerID"
    SalesPerson ||--o{ SalesOrderHeader : "SalesPersonID"
    SalesTerritory ||--o{ SalesOrderHeader : "TerritoryID"
    SalesOrderHeader ||--o{ SalesOrderHeaderSalesReason : "SalesOrderID"
    SalesReason ||--o{ SalesOrderHeaderSalesReason : "SalesReasonID"
    Employee ||--o{ SalesPerson : "BusinessEntityID"
    SalesTerritory ||--o{ SalesPerson : "TerritoryID"
    SalesPerson ||--o{ SalesPersonQuotaHistory : "BusinessEntityID"
    StateProvince ||--o{ SalesTaxRate : "StateProvinceID"
    CountryRegion ||--o{ SalesTerritory : "CountryRegionCode"
    SalesPerson ||--o{ SalesTerritoryHistory : "BusinessEntityID"
    SalesTerritory ||--o{ SalesTerritoryHistory : "TerritoryID"
    Product ||--o{ ShoppingCartItem : "ProductID"
    Product ||--o{ SpecialOfferProduct : "ProductID"
    SpecialOffer ||--o{ SpecialOfferProduct : "SpecialOfferID"
    BusinessEntity ||--o{ Store : "BusinessEntityID"
    SalesPerson ||--o{ Store : "SalesPersonID"
```

## Tables with no foreign keys

`Production.TransactionHistoryArchive` (not linked to any other table by a constraint).
