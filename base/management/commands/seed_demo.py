"""Seed the demo product catalogue (idempotent).

Usage: python manage.py seed_demo
Safe to run more than once: products are matched by name.
"""
from django.core.management.base import BaseCommand

from base.models import Product
from base.products import products


class Command(BaseCommand):
    help = "Create the demo products from base/products.py if missing"

    def handle(self, *args, **options):
        created = 0
        for item in products:
            _, was_created = Product.objects.get_or_create(
                name=item["name"],
                defaults={
                    "image": item["image"].lstrip("/"),
                    "brand": item["brand"],
                    "category": item["category"],
                    "description": item["description"],
                    "rating": item["rating"],
                    "numReviews": item["numReviews"],
                    "price": item["price"],
                    "countInStock": item["countInStock"],
                },
            )
            created += was_created
        self.stdout.write(
            self.style.SUCCESS(
                f"seed_demo: {created} created, {len(products) - created} already existed"
            )
        )
