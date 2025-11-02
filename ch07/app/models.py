from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy import Column, BigInteger, Text

Base = declarative_base()

class User(Base):
    __tablename__ = "users"
    id = Column(BigInteger, primary_key=True, index=True)
    name = Column(Text)

class Item(Base):
    __tablename__ = "items"
    id = Column(BigInteger, primary_key=True, index=True)
    title = Column(Text)
    category = Column(Text)
