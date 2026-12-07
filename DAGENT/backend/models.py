
from sqlalchemy import (
    Column,
    Integer,
    String,
    Text,
    Enum,
    ForeignKey,
    DECIMAL,
    DateTime,
    Boolean,
    TIMESTAMP,
    text,
)
from database import Base


# TABLE 1: USERS
class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, autoincrement=True)
    full_name = Column(String(100), nullable=False)
    email = Column(String(150), nullable=False, unique=True)
    password_hash = Column(String(255), nullable=False)
    role = Column(
        Enum("admin", "partner"),
        nullable=False,
        server_default=text("'partner'")
    )
    phone = Column(String(20), nullable=True)
    status = Column(
        Enum("active", "inactive"),
        nullable=False,
        server_default=text("'active'")
    )
    created_at = Column(
        TIMESTAMP,
        nullable=True,
        server_default=text("CURRENT_TIMESTAMP")
    )


# TABLE 2: PARTNERS
class Partner(Base):
    __tablename__ = "partners"

    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(
        Integer,
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        unique=True
    )
    vehicle_type = Column(String(60), server_default=text("'Two Wheeler'"))
    vehicle_number = Column(String(30), nullable=True)
    availability = Column(
        Enum("available", "busy", "unavailable"),
        nullable=False,
        server_default=text("'available'")
    )
    reliability_score = Column(
        DECIMAL(5, 2),
        nullable=False,
        server_default=text("80.00")
    )
    created_at = Column(
        TIMESTAMP,
        nullable=True,
        server_default=text("CURRENT_TIMESTAMP")
    )


# TABLE 3: ORDERS
class Order(Base):
    __tablename__ = "orders"

    id = Column(Integer, primary_key=True, autoincrement=True)
    order_code = Column(String(30), nullable=False, unique=True)
    customer_name = Column(String(100), nullable=False)
    pickup_location = Column(String(255), nullable=False)
    delivery_location = Column(String(255), nullable=False)
    description = Column(Text, nullable=True)
    assigned_partner_id = Column(
        Integer,
        ForeignKey("partners.id", ondelete="SET NULL"),
        nullable=True
    )
    status = Column(
        Enum("Pending", "Assigned", "In Transit", "Delivered", "Cancelled"),
        nullable=False,
        server_default=text("'Pending'")
    )
    created_by = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False
    )
    created_at = Column(
        TIMESTAMP,
        nullable=True,
        server_default=text("CURRENT_TIMESTAMP")
    )


# TABLE 4: EMERGENCY REQUESTS
class EmergencyRequest(Base):
    __tablename__ = "emergency_requests"

    id = Column(Integer, primary_key=True, autoincrement=True)
    order_id = Column(
        Integer,
        ForeignKey("orders.id"),
        nullable=False
    )
    requesting_partner_id = Column(
        Integer,
        ForeignKey("partners.id"),
        nullable=False
    )
    reason = Column(String(255), nullable=False)
    status = Column(
        Enum(
            "Pending",
            "Partner Assigned",
            "Approved",
            "Rejected",
            "Handover Complete",
            "Completed"
        ),
        nullable=False,
        server_default=text("'Pending'")
    )
    replacement_partner_id = Column(
        Integer,
        ForeignKey("partners.id"),
        nullable=True
    )
    otp_hash = Column(String(255), nullable=True)
    otp_expires_at = Column(DateTime, nullable=True)
    otp_verified = Column(
        Boolean,
        nullable=False,
        server_default=text("0")
    )
    created_at = Column(
        TIMESTAMP,
        nullable=True,
        server_default=text("CURRENT_TIMESTAMP")
    )


# TABLE 5: PAYMENTS
class Payment(Base):
    __tablename__ = "payments"

    id = Column(Integer, primary_key=True, autoincrement=True)
    emergency_id = Column(
        Integer,
        ForeignKey("emergency_requests.id"),
        nullable=False,
        unique=True
    )
    original_partner_amount = Column(
        DECIMAL(10, 2),
        nullable=False,
        server_default=text("0.00")
    )
    replacement_partner_amount = Column(
        DECIMAL(10, 2),
        nullable=False,
        server_default=text("0.00")
    )
    total_amount = Column(
        DECIMAL(10, 2),
        nullable=False,
        server_default=text("0.00")
    )
    created_at = Column(
        TIMESTAMP,
        nullable=True,
        server_default=text("CURRENT_TIMESTAMP")
    )


# TABLE 6: ACTIVITY LOGS
class ActivityLog(Base):
    __tablename__ = "activity_logs"

    id = Column(Integer, primary_key=True, autoincrement=True)
    user_id = Column(
        Integer,
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True
    )
    action = Column(String(255), nullable=False)
    created_at = Column(
        TIMESTAMP,
        nullable=True,
        server_default=text("CURRENT_TIMESTAMP")
    )
