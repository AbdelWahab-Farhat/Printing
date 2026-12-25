import 'dart:io' show Platform;

import 'package:dayaa/core/config/app_config.dart';
import 'package:dayaa/core/files/attachment_picker.dart';
import 'package:dayaa/core/files/attachment_picker_impl.dart';
import 'package:dayaa/core/files/device_saver.dart';
import 'package:dayaa/core/files/device_saver_impl.dart';
import 'package:dayaa/core/files/profile_photo_picker.dart';
import 'package:dayaa/core/network/api_endpoints.dart';
import 'package:dayaa/core/network/dio_client.dart';
import 'package:dayaa/core/push/push_arrivals.dart';
import 'package:dayaa/core/push/push_service.dart';
import 'package:dayaa/core/realtime/channel_signer.dart';
import 'package:dayaa/core/realtime/pusher_realtime_client.dart';
import 'package:dayaa/core/realtime/realtime_client.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/storage/quick_access_store.dart';
import 'package:dayaa/core/storage/token_storage.dart';
import 'package:dayaa/core/store_update/store_update.dart';
import 'package:dayaa/core/voice/voice_note_cache.dart';
import 'package:dayaa/core/voice/voice_playback.dart';
import 'package:dayaa/features/access/presentation/viewmodel/add_employee_cubit.dart';
import 'package:dayaa/features/access/presentation/viewmodel/employee_detail_cubit.dart';
import 'package:dayaa/features/access/presentation/viewmodel/employee_form_cubit.dart';
import 'package:dayaa/features/access/presentation/viewmodel/role_detail_cubit.dart';
import 'package:dayaa/features/access/presentation/viewmodel/role_form_cubit.dart';
import 'package:dayaa/features/access/presentation/viewmodel/roles_cubit.dart';
import 'package:dayaa/features/access/presentation/viewmodel/user_roles_cubit.dart';
import 'package:dayaa/features/access/presentation/viewmodel/users_cubit.dart';
import 'package:dayaa/features/access/repositories/access_repository.dart';
import 'package:dayaa/features/access/repositories/access_repository_impl.dart';
import 'package:dayaa/features/access/usecases/change_user_photo.dart';
import 'package:dayaa/features/access/usecases/create_role.dart';
import 'package:dayaa/features/access/usecases/create_user.dart';
import 'package:dayaa/features/access/usecases/delete_role.dart';
import 'package:dayaa/features/access/usecases/get_permissions.dart';
import 'package:dayaa/features/access/usecases/get_role.dart';
import 'package:dayaa/features/access/usecases/get_roles.dart';
import 'package:dayaa/features/access/usecases/get_user.dart';
import 'package:dayaa/features/access/usecases/get_users.dart';
import 'package:dayaa/features/access/usecases/set_employee_service_price.dart';
import 'package:dayaa/features/access/usecases/set_user_activation.dart';
import 'package:dayaa/features/access/usecases/set_user_auto_salary.dart';
import 'package:dayaa/features/access/usecases/set_user_password.dart';
import 'package:dayaa/features/access/usecases/set_user_salary.dart';
import 'package:dayaa/features/access/usecases/sync_user_roles.dart';
import 'package:dayaa/features/access/usecases/update_role.dart';
import 'package:dayaa/features/access/usecases/update_user.dart';
import 'package:dayaa/features/audit/repositories/audit_repository.dart';
import 'package:dayaa/features/audit/repositories/audit_repository_impl.dart';
import 'package:dayaa/features/audit/usecases/get_activity_log.dart';
import 'package:dayaa/features/auth/presentation/viewmodel/login_cubit.dart';
import 'package:dayaa/features/auth/presentation/viewmodel/logout_cubit.dart';
import 'package:dayaa/features/auth/repositories/auth_repository.dart';
import 'package:dayaa/features/auth/repositories/auth_repository_impl.dart';
import 'package:dayaa/features/auth/usecases/change_my_photo.dart';
import 'package:dayaa/features/auth/usecases/get_current_user.dart';
import 'package:dayaa/features/auth/usecases/has_stored_session.dart';
import 'package:dayaa/features/auth/usecases/login.dart';
import 'package:dayaa/features/auth/usecases/logout.dart';
import 'package:dayaa/features/branches/branch_repository.dart';
import 'package:dayaa/features/branches/branches_cubit.dart';
import 'package:dayaa/features/business_fields/presentation/viewmodel/business_fields_cubit.dart';
import 'package:dayaa/features/business_fields/presentation/viewmodel/save_business_field_cubit.dart';
import 'package:dayaa/features/business_fields/repositories/business_field_repository.dart';
import 'package:dayaa/features/business_fields/repositories/business_field_repository_impl.dart';
import 'package:dayaa/features/business_fields/usecases/delete_business_field.dart';
import 'package:dayaa/features/business_fields/usecases/get_business_fields.dart';
import 'package:dayaa/features/business_fields/usecases/save_business_field.dart';
import 'package:dayaa/features/business_fields/usecases/set_business_field_activation.dart';
import 'package:dayaa/features/carrier/presentation/viewmodel/nawris_geography_cubit.dart';
import 'package:dayaa/features/carrier/presentation/viewmodel/nawris_settlement_cubit.dart';
import 'package:dayaa/features/carrier/presentation/viewmodel/nawris_settlement_imports_cubit.dart';
import 'package:dayaa/features/carrier/repositories/carrier_repository.dart';
import 'package:dayaa/features/carrier/repositories/carrier_repository_impl.dart';
import 'package:dayaa/features/carrier/usecases/lodge_order.dart';
import 'package:dayaa/features/carrier/usecases/nawris_geography.dart';
import 'package:dayaa/features/carrier/usecases/nawris_settlement.dart';
import 'package:dayaa/features/carrier/usecases/release_shipment.dart';
import 'package:dayaa/features/carrier/usecases/sync_carrier_money.dart';
import 'package:dayaa/features/cities/presentation/viewmodel/cities_cubit.dart';
import 'package:dayaa/features/cities/presentation/viewmodel/city_regions_cubit.dart';
import 'package:dayaa/features/cities/repositories/city_repository.dart';
import 'package:dayaa/features/cities/repositories/city_repository_impl.dart';
import 'package:dayaa/features/cities/usecases/get_cities.dart';
import 'package:dayaa/features/cities/usecases/get_city_regions.dart';
import 'package:dayaa/features/comments/models/comment_subject.dart';
import 'package:dayaa/features/comments/presentation/viewmodel/comments_cubit.dart';
import 'package:dayaa/features/comments/repositories/comment_repository.dart';
import 'package:dayaa/features/comments/repositories/comment_repository_impl.dart';
import 'package:dayaa/features/comments/usecases/add_comment.dart';
import 'package:dayaa/features/comments/usecases/delete_comment.dart';
import 'package:dayaa/features/comments/usecases/edit_comment.dart';
import 'package:dayaa/features/comments/usecases/get_comments.dart';
import 'package:dayaa/features/customer_messages/repositories/customer_messages_repository.dart';
import 'package:dayaa/features/customer_messages/repositories/customer_messages_repository_impl.dart';
import 'package:dayaa/features/customer_messages/usecases/customer_messages_usecases.dart';
import 'package:dayaa/features/customers/presentation/viewmodel/add_customer_cubit.dart';
import 'package:dayaa/features/customers/presentation/viewmodel/customer_designs_cubit.dart';
import 'package:dayaa/features/customers/presentation/viewmodel/customer_detail_cubit.dart';
import 'package:dayaa/features/customers/presentation/viewmodel/customer_order_counts_cubit.dart';
import 'package:dayaa/features/customers/presentation/viewmodel/customers_cubit.dart';
import 'package:dayaa/features/customers/repositories/customer_design_repository.dart';
import 'package:dayaa/features/customers/repositories/customer_design_repository_impl.dart';
import 'package:dayaa/features/customers/repositories/customer_repository.dart';
import 'package:dayaa/features/customers/repositories/customer_repository_impl.dart';
import 'package:dayaa/features/customers/usecases/create_customer.dart';
import 'package:dayaa/features/customers/usecases/delete_customer_design.dart';
import 'package:dayaa/features/customers/usecases/get_customer.dart';
import 'package:dayaa/features/customers/usecases/get_customer_designs.dart';
import 'package:dayaa/features/customers/usecases/get_customers.dart';
import 'package:dayaa/features/customers/usecases/rename_customer_design.dart';
import 'package:dayaa/features/customers/usecases/save_design_to_device.dart';
import 'package:dayaa/features/customers/usecases/set_customer_activation.dart';
import 'package:dayaa/features/customers/usecases/set_customer_design_colors.dart';
import 'package:dayaa/features/customers/usecases/update_customer.dart';
import 'package:dayaa/features/customers/usecases/upload_customer_design.dart';
import 'package:dayaa/features/design_tickets/presentation/viewmodel/design_ticket_detail_cubit.dart';
import 'package:dayaa/features/design_tickets/presentation/viewmodel/design_ticket_thread_cubit.dart';
import 'package:dayaa/features/design_tickets/presentation/viewmodel/design_tickets_cubit.dart';
import 'package:dayaa/features/design_tickets/repositories/design_ticket_repository.dart';
import 'package:dayaa/features/design_tickets/repositories/design_ticket_repository_impl.dart';
import 'package:dayaa/features/design_tickets/repositories/design_ticket_thread_repository.dart';
import 'package:dayaa/features/design_tickets/repositories/design_ticket_thread_repository_impl.dart';
import 'package:dayaa/features/design_tickets/usecases/design_ticket_thread_usecases.dart';
import 'package:dayaa/features/design_tickets/usecases/design_ticket_usecases.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/balance_visibility_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/bank_account_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/credit_categories_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/employee_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/employee_wallet_entries_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_withdrawal_requests_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_action_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_queue_cubit.dart';
import 'package:dayaa/features/employee_wallet/repositories/balance_visibility_repository.dart';
import 'package:dayaa/features/employee_wallet/repositories/balance_visibility_repository_impl.dart';
import 'package:dayaa/features/employee_wallet/repositories/employee_wallet_repository.dart';
import 'package:dayaa/features/employee_wallet/repositories/employee_wallet_repository_impl.dart';
import 'package:dayaa/features/employee_wallet/repositories/withdrawal_request_repository.dart';
import 'package:dayaa/features/employee_wallet/repositories/withdrawal_request_repository_impl.dart';
import 'package:dayaa/features/employee_wallet/usecases/employee_wallet_usecases.dart';
import 'package:dayaa/features/employee_wallet/usecases/withdrawal_request_usecases.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_attempts_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_board_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_log_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_reassign_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_settings_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_workers_cubit.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:dayaa/features/followups/repositories/followup_repository_impl.dart';
import 'package:dayaa/features/home/presentation/viewmodel/home_cubit.dart';
import 'package:dayaa/features/home/repositories/home_repository.dart';
import 'package:dayaa/features/home/repositories/home_repository_impl.dart';
import 'package:dayaa/features/home/usecases/get_home_summary.dart';
import 'package:dayaa/features/instant_orders/presentation/viewmodel/instant_order_cubit.dart';
import 'package:dayaa/features/instant_orders/repositories/instant_order_repository.dart';
import 'package:dayaa/features/instant_prices/presentation/viewmodel/instant_price_readers_cubit.dart';
import 'package:dayaa/features/instant_prices/presentation/viewmodel/instant_prices_cubit.dart';
import 'package:dayaa/features/instant_prices/repositories/instant_price_repository.dart';
import 'package:dayaa/features/instant_prices/repositories/instant_price_repository_impl.dart';
import 'package:dayaa/features/instant_prices/repositories/instant_price_store.dart';
import 'package:dayaa/features/instant_prices/usecases/acknowledge_instant_prices.dart';
import 'package:dayaa/features/instant_prices/usecases/get_instant_price_readers.dart';
import 'package:dayaa/features/instant_prices/usecases/get_instant_prices.dart';
import 'package:dayaa/features/internal_tickets/models/internal_ticket_query.dart';
import 'package:dayaa/features/internal_tickets/presentation/viewmodel/internal_thread_cubit.dart';
import 'package:dayaa/features/internal_tickets/presentation/viewmodel/internal_tickets_cubit.dart';
import 'package:dayaa/features/internal_tickets/presentation/viewmodel/internal_tickets_home_cubit.dart';
import 'package:dayaa/features/internal_tickets/presentation/viewmodel/new_internal_ticket_cubit.dart';
import 'package:dayaa/features/internal_tickets/repositories/internal_tickets_repository.dart';
import 'package:dayaa/features/internal_tickets/repositories/internal_tickets_repository_impl.dart';
import 'package:dayaa/features/internal_tickets/usecases/internal_tickets_usecases.dart';
import 'package:dayaa/features/investment_fund/repositories/fund_breakdown_repository.dart';
import 'package:dayaa/features/investment_fund/repositories/fund_breakdown_repository_impl.dart';
import 'package:dayaa/features/investment_fund/repositories/investment_fund_repository.dart';
import 'package:dayaa/features/investment_fund/repositories/investment_fund_repository_impl.dart';
import 'package:dayaa/features/investment_fund/repositories/period_expenses_repository.dart';
import 'package:dayaa/features/investment_fund/repositories/period_expenses_repository_impl.dart';
import 'package:dayaa/features/investment_fund/usecases/fund_breakdown_usecases.dart';
import 'package:dayaa/features/investment_fund/usecases/investment_fund_usecases.dart';
import 'package:dayaa/features/investment_fund/usecases/period_expenses_usecases.dart';
import 'package:dayaa/features/investment_settings/repositories/investment_settings_repository.dart';
import 'package:dayaa/features/investment_settings/repositories/investment_settings_repository_impl.dart';
import 'package:dayaa/features/investment_settings/usecases/investment_settings_usecases.dart';
import 'package:dayaa/features/investor_portal/presentation/viewmodel/investor_portal_cubit.dart';
import 'package:dayaa/features/investor_portal/repositories/investor_portal_repository.dart';
import 'package:dayaa/features/investor_portal/repositories/investor_portal_repository_impl.dart';
import 'package:dayaa/features/investor_portal/usecases/get_investor_portfolio.dart';
import 'package:dayaa/features/investors/presentation/viewmodel/deal_detail_cubit.dart';
import 'package:dayaa/features/investors/presentation/viewmodel/deal_orders_cubit.dart';
import 'package:dayaa/features/investors/presentation/viewmodel/deals_cubit.dart';
import 'package:dayaa/features/investors/presentation/viewmodel/investor_detail_cubit.dart';
import 'package:dayaa/features/investors/presentation/viewmodel/investor_statement_cubit.dart';
import 'package:dayaa/features/investors/presentation/viewmodel/investors_cubit.dart';
import 'package:dayaa/features/investors/presentation/viewmodel/order_investor_shares_cubit.dart';
import 'package:dayaa/features/investors/presentation/viewmodel/profit_sources_cubit.dart';
import 'package:dayaa/features/investors/repositories/investor_repository.dart';
import 'package:dayaa/features/investors/repositories/investor_repository_impl.dart';
import 'package:dayaa/features/investors/usecases/investor_usecases.dart';
import 'package:dayaa/features/location/presentation/viewmodel/pick_location_cubit.dart';
import 'package:dayaa/features/location/repositories/geocoding_repository.dart';
import 'package:dayaa/features/location/repositories/geocoding_repository_impl.dart';
import 'package:dayaa/features/location/usecases/search_places.dart';
import 'package:dayaa/features/manufacturing_cost_rates/presentation/viewmodel/manufacturing_cost_rates_cubit.dart';
import 'package:dayaa/features/manufacturing_cost_rates/presentation/viewmodel/save_manufacturing_cost_rate_cubit.dart';
import 'package:dayaa/features/manufacturing_cost_rates/repositories/manufacturing_cost_rate_repository.dart';
import 'package:dayaa/features/manufacturing_cost_rates/repositories/manufacturing_cost_rate_repository_impl.dart';
import 'package:dayaa/features/manufacturing_cost_rates/usecases/manufacturing_cost_rate_usecases.dart';
import 'package:dayaa/features/notifications/presentation/viewmodel/notifications_cubit.dart';
import 'package:dayaa/features/notifications/presentation/viewmodel/push_preferences_cubit.dart';
import 'package:dayaa/features/notifications/presentation/viewmodel/unread_badge_cubit.dart';
import 'package:dayaa/features/notifications/repositories/notifications_repository.dart';
import 'package:dayaa/features/notifications/repositories/notifications_repository_impl.dart';
import 'package:dayaa/features/notifications/usecases/get_notifications.dart';
import 'package:dayaa/features/notifications/usecases/get_push_preferences.dart';
import 'package:dayaa/features/notifications/usecases/get_unread_count.dart';
import 'package:dayaa/features/notifications/usecases/mark_all_read.dart';
import 'package:dayaa/features/notifications/usecases/mark_notification_read.dart';
import 'package:dayaa/features/notifications/usecases/register_device_token.dart';
import 'package:dayaa/features/notifications/usecases/release_device_token.dart';
import 'package:dayaa/features/notifications/usecases/send_announcement.dart';
import 'package:dayaa/features/notifications/usecases/set_push_preference.dart';
import 'package:dayaa/features/online_payments/presentation/viewmodel/online_payment_methods_cubit.dart';
import 'package:dayaa/features/online_payments/presentation/viewmodel/online_payments_cubit.dart';
import 'package:dayaa/features/online_payments/repositories/online_payment_repository.dart';
import 'package:dayaa/features/online_payments/repositories/online_payment_repository_impl.dart';
import 'package:dayaa/features/online_payments/usecases/online_payment_usecases.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundle_cubit.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundles_cubit.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository_impl.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/orders_filter.dart';
import 'package:dayaa/features/orders/models/payment_settlement.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/archived_orders_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/filtered_orders_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/line_quote_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/manage_order_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_detail_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_invoice_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_payments_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_status_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/order_tickets_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/orders_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/payment_review_queue_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/payment_settlement_cubit.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/take_order_cubit.dart';
import 'package:dayaa/features/orders/repositories/order_payment_repository.dart';
import 'package:dayaa/features/orders/repositories/order_payment_repository_impl.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';
import 'package:dayaa/features/orders/repositories/order_repository_impl.dart';
import 'package:dayaa/features/orders/usecases/archive_order.dart';
import 'package:dayaa/features/orders/usecases/change_delivery_payer.dart';
import 'package:dayaa/features/orders/usecases/change_order_compensation.dart';
import 'package:dayaa/features/orders/usecases/change_order_status.dart';
import 'package:dayaa/features/orders/usecases/confirm_deposit_receipt.dart';
import 'package:dayaa/features/orders/usecases/confirm_ready_message.dart';
import 'package:dayaa/features/orders/usecases/get_archived_orders.dart';
import 'package:dayaa/features/orders/usecases/get_order.dart';
import 'package:dayaa/features/orders/usecases/get_order_counts.dart';
import 'package:dayaa/features/orders/usecases/get_order_tickets.dart';
import 'package:dayaa/features/orders/usecases/get_orders.dart';
import 'package:dayaa/features/orders/usecases/manage_order_designs.dart';
import 'package:dayaa/features/orders/usecases/manage_order_payments.dart';
import 'package:dayaa/features/orders/usecases/record_scrap_loss.dart';
import 'package:dayaa/features/orders/usecases/record_vendor_cost.dart';
import 'package:dayaa/features/orders/usecases/save_order_invoice_pdf.dart';
import 'package:dayaa/features/orders/usecases/set_order_design_fee.dart';
import 'package:dayaa/features/orders/usecases/set_order_shortages.dart';
import 'package:dayaa/features/orders/usecases/take_order.dart';
import 'package:dayaa/features/orders/usecases/undo_order_status.dart';
import 'package:dayaa/features/orders/usecases/update_order_invoice.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/past_print_schedules_cubit.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_cubit.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/print_schedule_pick_cubit.dart';
import 'package:dayaa/features/print_schedule/repositories/print_schedule_repository.dart';
import 'package:dayaa/features/print_schedule/repositories/print_schedule_repository_impl.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';
import 'package:dayaa/features/products/presentation/viewmodel/archived_products_cubit.dart';
import 'package:dayaa/features/products/presentation/viewmodel/product_categories_cubit.dart';
import 'package:dayaa/features/products/presentation/viewmodel/product_detail_cubit.dart';
import 'package:dayaa/features/products/presentation/viewmodel/product_images_cubit.dart';
import 'package:dayaa/features/products/presentation/viewmodel/products_cubit.dart';
import 'package:dayaa/features/products/presentation/viewmodel/save_product_category_cubit.dart';
import 'package:dayaa/features/products/presentation/viewmodel/save_product_cubit.dart';
import 'package:dayaa/features/products/repositories/product_category_repository.dart';
import 'package:dayaa/features/products/repositories/product_category_repository_impl.dart';
import 'package:dayaa/features/products/repositories/product_repository.dart';
import 'package:dayaa/features/products/repositories/product_repository_impl.dart';
import 'package:dayaa/features/products/usecases/archive_product.dart';
import 'package:dayaa/features/products/usecases/delete_product_category.dart';
import 'package:dayaa/features/products/usecases/delete_product_image.dart';
import 'package:dayaa/features/products/usecases/get_price_quote.dart';
import 'package:dayaa/features/products/usecases/get_product.dart';
import 'package:dayaa/features/products/usecases/get_product_categories.dart';
import 'package:dayaa/features/products/usecases/get_products.dart';
import 'package:dayaa/features/products/usecases/reorder_product_categories.dart';
import 'package:dayaa/features/products/usecases/save_product.dart';
import 'package:dayaa/features/products/usecases/save_product_category.dart';
import 'package:dayaa/features/products/usecases/set_primary_product_image.dart';
import 'package:dayaa/features/products/usecases/set_product_category_activation.dart';
import 'package:dayaa/features/products/usecases/set_product_category_image.dart';
import 'package:dayaa/features/products/usecases/upload_product_image.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_orders_filter.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/filtered_purchase_orders_cubit.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/purchase_order_detail_cubit.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/purchase_orders_cubit.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/return_to_vendor_cubit.dart';
import 'package:dayaa/features/purchase_orders/presentation/viewmodel/save_purchase_order_cubit.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart';
import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository_impl.dart';
import 'package:dayaa/features/purchase_orders/usecases/purchase_order_usecases.dart';
import 'package:dayaa/features/reports/presentation/viewmodel/profit_and_loss_cubit.dart';
import 'package:dayaa/features/reports/presentation/viewmodel/sales_statistics_cubit.dart';
import 'package:dayaa/features/reports/repositories/report_repository.dart';
import 'package:dayaa/features/reports/repositories/report_repository_impl.dart';
import 'package:dayaa/features/reports/usecases/get_discounted_orders.dart';
import 'package:dayaa/features/reports/usecases/get_profit_and_loss.dart';
import 'package:dayaa/features/reports/usecases/get_sales_statistics.dart';
import 'package:dayaa/features/settings/presentation/viewmodel/settings_cubit.dart';
import 'package:dayaa/features/settings/repositories/settings_repository.dart';
import 'package:dayaa/features/settings/repositories/settings_repository_impl.dart';
import 'package:dayaa/features/settings/usecases/get_settings.dart';
import 'package:dayaa/features/settings/usecases/set_notifications_enabled.dart';
import 'package:dayaa/features/shipping_companies/presentation/viewmodel/save_shipping_company_cubit.dart';
import 'package:dayaa/features/shipping_companies/presentation/viewmodel/shipping_companies_cubit.dart';
import 'package:dayaa/features/shipping_companies/repositories/shipping_company_repository.dart';
import 'package:dayaa/features/shipping_companies/repositories/shipping_company_repository_impl.dart';
import 'package:dayaa/features/shipping_companies/usecases/get_shipping_companies.dart';
import 'package:dayaa/features/shipping_companies/usecases/save_shipping_company.dart';
import 'package:dayaa/features/shortages/presentation/viewmodel/save_shortage_cubit.dart';
import 'package:dayaa/features/shortages/presentation/viewmodel/shortage_detail_cubit.dart';
import 'package:dayaa/features/shortages/presentation/viewmodel/shortages_cubit.dart';
import 'package:dayaa/features/shortages/repositories/shortage_repository.dart';
import 'package:dayaa/features/shortages/repositories/shortage_repository_impl.dart';
import 'package:dayaa/features/shortages/usecases/shortage_usecases.dart';
import 'package:dayaa/features/splash/presentation/viewmodel/splash_cubit.dart';
import 'package:dayaa/features/stock_item_groups/presentation/viewmodel/save_stock_item_group_cubit.dart';
import 'package:dayaa/features/stock_item_groups/presentation/viewmodel/stock_item_group_items_cubit.dart';
import 'package:dayaa/features/stock_item_groups/presentation/viewmodel/stock_item_groups_cubit.dart';
import 'package:dayaa/features/stock_item_groups/repositories/stock_item_group_repository.dart';
import 'package:dayaa/features/stock_item_groups/repositories/stock_item_group_repository_impl.dart';
import 'package:dayaa/features/stock_item_groups/usecases/delete_stock_item_group.dart';
import 'package:dayaa/features/stock_item_groups/usecases/get_stock_item_group.dart';
import 'package:dayaa/features/stock_item_groups/usecases/get_stock_item_groups.dart';
import 'package:dayaa/features/stock_item_groups/usecases/save_stock_item_group.dart';
import 'package:dayaa/features/stock_items/presentation/viewmodel/save_stock_item_cubit.dart';
import 'package:dayaa/features/stock_items/presentation/viewmodel/stock_item_links_cubit.dart';
import 'package:dayaa/features/stock_items/presentation/viewmodel/stock_items_cubit.dart';
import 'package:dayaa/features/stock_items/repositories/stock_item_repository.dart';
import 'package:dayaa/features/stock_items/repositories/stock_item_repository_impl.dart';
import 'package:dayaa/features/stock_items/usecases/delete_stock_item.dart';
import 'package:dayaa/features/stock_items/usecases/get_stock_item.dart';
import 'package:dayaa/features/stock_items/usecases/get_stock_items.dart';
import 'package:dayaa/features/stock_items/usecases/save_stock_item.dart';
import 'package:dayaa/features/stock_items/usecases/set_stock_item_unit.dart';
import 'package:dayaa/features/stock_items/usecases/set_stock_item_variants.dart';
import 'package:dayaa/features/support/presentation/viewmodel/support_tickets_cubit.dart';
import 'package:dayaa/features/support/presentation/viewmodel/ticket_thread_cubit.dart';
import 'package:dayaa/features/support/repositories/support_repository.dart';
import 'package:dayaa/features/support/repositories/support_repository_impl.dart';
import 'package:dayaa/features/support/usecases/support_usecases.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/bag_preview_cubit.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/manage_preview_mockups_cubit.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/preview_mockups_cubit.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/price_calculator_cubit.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/qr_tool_cubit.dart';
import 'package:dayaa/features/tools/presentation/viewmodel/save_preview_mockup_cubit.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository.dart';
import 'package:dayaa/features/tools/repositories/preview_mockup_repository_impl.dart';
import 'package:dayaa/features/tools/usecases/create_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/delete_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/generate_qr_code.dart';
import 'package:dayaa/features/tools/usecases/get_all_preview_mockups.dart';
import 'package:dayaa/features/tools/usecases/get_preview_mockups.dart';
import 'package:dayaa/features/tools/usecases/load_design_image.dart';
import 'package:dayaa/features/tools/usecases/load_mockup_image.dart';
import 'package:dayaa/features/tools/usecases/reorder_preview_mockups.dart';
import 'package:dayaa/features/tools/usecases/replace_preview_mockup_image.dart';
import 'package:dayaa/features/tools/usecases/save_bag_preview_image.dart';
import 'package:dayaa/features/tools/usecases/save_qr_code_image.dart';
import 'package:dayaa/features/tools/usecases/update_preview_mockup.dart';
import 'package:dayaa/features/treasury/repositories/treasury_repository.dart';
import 'package:dayaa/features/treasury/repositories/treasury_repository_impl.dart';
import 'package:dayaa/features/treasury/usecases/save_account_statement_pdf.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:dayaa/features/vendors/models/vendor.dart';
import 'package:dayaa/features/vendors/presentation/viewmodel/save_vendor_cubit.dart';
import 'package:dayaa/features/vendors/presentation/viewmodel/vendor_detail_cubit.dart';
import 'package:dayaa/features/vendors/presentation/viewmodel/vendor_purchase_order_counts_cubit.dart';
import 'package:dayaa/features/vendors/presentation/viewmodel/vendors_cubit.dart';
import 'package:dayaa/features/vendors/repositories/vendor_repository.dart';
import 'package:dayaa/features/vendors/repositories/vendor_repository_impl.dart';
import 'package:dayaa/features/vendors/usecases/get_vendors.dart';
import 'package:dayaa/features/vendors/usecases/save_vendor.dart';
import 'package:dayaa/features/wallet/presentation/viewmodel/customer_wallet_cubit.dart';
import 'package:dayaa/features/wallet/presentation/viewmodel/wallet_entries_cubit.dart';
import 'package:dayaa/features/wallet/repositories/wallet_repository.dart';
import 'package:dayaa/features/wallet/repositories/wallet_repository_impl.dart';
import 'package:dayaa/features/wallet/usecases/wallet_usecases.dart';
import 'package:dayaa/features/warehouses/presentation/viewmodel/record_movement_cubit.dart';
import 'package:dayaa/features/warehouses/presentation/viewmodel/save_warehouse_cubit.dart';
import 'package:dayaa/features/warehouses/presentation/viewmodel/shelf_balance_cubit.dart';
import 'package:dayaa/features/warehouses/presentation/viewmodel/stock_batches_cubit.dart';
import 'package:dayaa/features/warehouses/presentation/viewmodel/stock_movements_cubit.dart';
import 'package:dayaa/features/warehouses/presentation/viewmodel/stock_summary_cubit.dart';
import 'package:dayaa/features/warehouses/presentation/viewmodel/warehouse_stocks_cubit.dart';
import 'package:dayaa/features/warehouses/presentation/viewmodel/warehouses_cubit.dart';
import 'package:dayaa/features/warehouses/repositories/warehouse_repository.dart';
import 'package:dayaa/features/warehouses/repositories/warehouse_repository_impl.dart';
import 'package:dayaa/features/warehouses/usecases/delete_warehouse.dart';
import 'package:dayaa/features/warehouses/usecases/get_stock_batches.dart';
import 'package:dayaa/features/warehouses/usecases/get_stock_movements.dart';
import 'package:dayaa/features/warehouses/usecases/get_stock_summary.dart';
import 'package:dayaa/features/warehouses/usecases/get_warehouse_stocks.dart';
import 'package:dayaa/features/warehouses/usecases/get_warehouses.dart';
import 'package:dayaa/features/warehouses/usecases/record_stock_movement.dart';
import 'package:dayaa/features/warehouses/usecases/revalue_stock_batch.dart';
import 'package:dayaa/features/warehouses/usecases/save_warehouse.dart';
import 'package:dayaa/features/warehouses/usecases/set_low_stock_threshold.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

/// Names the geocoder's own `Dio`, so nothing resolves it by accident.
///
/// See `Injector._registerLocation` for why a second client exists at all.
const String geocoderDio = 'geocoder';

/// Wires the object graph. Nothing else in the app calls `GetIt.registerX`.
///
/// **Which registration to use.** The choice is not stylistic — it decides whether two screens
/// see the same data:
///
/// | Kind | Use for | Why |
/// |---|---|---|
/// | `registerSingleton` | things that must exist before `runApp` (Dio, prefs) | already built |
/// | `registerLazySingleton` | repositories, use cases, app-wide Cubits | built once, on first use |
/// | `registerFactory` | screen-scoped Cubits | a fresh one per screen, so a closed Cubit is never reused |
///
/// A screen-scoped Cubit registered as a singleton is the classic bug here: `close()` on the
/// first screen leaves every later one emitting into a dead stream.
abstract final class Injector {
  static bool _isInitialized = false;

  static Future<void> init({
    required Future<void> Function() onUnauthorized,
  }) async {
    if (_isInitialized) {
      debugPrint('⚠️ Injector already initialised — skipping');

      return;
    }

    final stopwatch = Stopwatch()..start();

    // ── things the rest of the graph needs before it can be built ──────────────
    await AppConfig.load();

    final prefs = await SharedPreferences.getInstance();
    const secureStorage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    );
    final tokens = TokenStorage(secureStorage);

    // Warms the in-memory cache so the first request and the first routing guard both have
    // the token without awaiting.
    await tokens.read();

    // Who is signed in and what they may do. Registered here beside the token rather than in
    // `_registerAuth()`, because everything in there serves the auth screens alone while this is
    // the one object every feature reads. It must exist before `Dio`: the interceptor holds it.
    final session = Session();

    sl
      ..registerSingleton<SharedPreferences>(prefs)
      ..registerSingleton<TokenStorage>(tokens)
      ..registerSingleton<Session>(session)
      // The sidebar's pinned pages, per employee, on this phone.
      ..registerSingleton<QuickAccessStore>(QuickAccessStore(prefs))
      ..registerSingleton<Dio>(
        DioClient.create(
          tokens: tokens,
          session: session,
          onUnauthorized: onUnauthorized,
          // Resolved lazily inside the closure, not captured: the repository is registered
          // further down and does not exist yet at this line.
          refreshSession: () => sl<AuthRepository>().currentUser().then((_) {}),
        ),
      )
      // Getting files off the device. Registered here rather than in a feature block because
      // nothing about it is a feature's: the same picker serves a customer's designs today and
      // an order's attachments next. Behind its interface so a widget test can substitute one
      // — both packages answer through a platform channel that does not exist under
      // `flutter_test`, so the real one would hang there.
      ..registerLazySingleton<AttachmentPicker>(AttachmentPickerImpl.new)
      // An employee's face, shrunk on the phone before it uploads — see ProfilePhotoPicker.
      ..registerLazySingleton<ProfilePhotoPicker>(ProfilePhotoPickerImpl.new)
      // والعكس: وضعُ ملفٍّ على الهاتف حيث يجده صاحبه — «الصور» أو «التنزيلات» أو «الملفات».
      ..registerLazySingleton<DeviceSaver>(DeviceSaverImpl.new)
      // «تحديث جديد» على آيفون. **بـDio غير المشترك** كمحرّك الخرائط: السؤال إلى Apple، وتوكن
      // الموظف لا يُرسل إليها. ويُبنى على آيفون وحده — `StoreUpdatePrompt` لا يطلبه على غيره.
      ..registerLazySingleton<StoreUpdate>(
        () => StoreUpdate(
          dio: Dio(
            BaseOptions(
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
            ),
          ),
          prefs: sl<SharedPreferences>(),
          installed: () async {
            final info = await PackageInfo.fromPlatform();

            return (bundleId: info.packageName, version: info.version);
          },
          osVersion: kIsWeb ? '' : Platform.operatingSystemVersion,
        ),
      )
      // البثّ الحيّ. **واحدٌ للتطبيق كله**، لأنه يعدّ المستمعين على كل قناة: نسختان كانتا
      // ستفتحان مقبسين وتُدخلان القناة مرتين. ويفتح اتصاله مع أول شاشةٍ تستمع ويغلقه مع آخرها.
      ..registerLazySingleton<RealtimeClient>(
        () => PusherRealtimeClient(
          endpoint: AppConfig.realtime,
          sign: apiChannelSigner(sl<Dio>(), RealtimeEndpoints.auth),
        ),
      );

    _registerAccess();
    _registerAudit();
    _registerAuth();
    _registerLocation();
    _registerHome();
    _registerInvestorPortal();
    _registerInvestors();
    _registerInvestmentSettings();
    _registerCustomerMessages();
    _registerInvestmentFund();
    _registerTreasury();
    _registerWallet();
    _registerEmployeeWallet();
    _registerOnlinePayments();
    _registerProducts();
    _registerCities();
    _registerBusinessFields();
    _registerProductCategories();
    _registerWarehouses();
    _registerStockItems();
    _registerStockItemGroups();
    _registerVendors();
    _registerPurchaseOrders();
    _registerManufacturingCostRates();
    _registerShippingCompanies();
    _registerShortages();
    _registerDesignTickets();
    _registerSupport();
    _registerInternalTickets();
    _registerCustomers();
    _registerSettings();
    _registerOrders();
    _registerOrderBundles();
    _registerPrintSchedule();
    _registerReports();
    _registerNotifications();
    _registerTools();

    _isInitialized = true;
    debugPrint('⏱️ injector ready in ${stopwatch.elapsed}');
  }

  /// The mailbox, the bell, and the push plumbing behind them.
  ///
  /// [UnreadBadgeCubit] is a **lazy singleton, not a factory**, and that is the one decision in
  /// here worth a sentence: the bell exists in two separate shells — the staff one and the
  /// investor portal — and both must show the same number. A factory would hand each its own
  /// count, so reading a notification would clear one bell and leave the other stale.
  ///
  /// [PushService] is a singleton for the same class of reason: it holds the stream
  /// subscriptions and the token last handed to the server, and a second instance would leave
  /// the first one still listening.
  static void _registerNotifications() {
    sl
      ..registerLazySingleton<NotificationsRepository>(
        () => NotificationsRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetNotifications>(
        () => GetNotifications(sl<NotificationsRepository>()),
      )
      ..registerLazySingleton<GetUnreadCount>(
        () => GetUnreadCount(sl<NotificationsRepository>()),
      )
      ..registerLazySingleton<MarkNotificationRead>(
        () => MarkNotificationRead(sl<NotificationsRepository>()),
      )
      ..registerLazySingleton<MarkAllRead>(
        () => MarkAllRead(sl<NotificationsRepository>()),
      )
      ..registerLazySingleton<RegisterDeviceToken>(
        () => RegisterDeviceToken(sl<NotificationsRepository>()),
      )
      ..registerLazySingleton<ReleaseDeviceToken>(
        () => ReleaseDeviceToken(sl<NotificationsRepository>()),
      )
      ..registerLazySingleton<SendAnnouncement>(
        () => SendAnnouncement(sl<NotificationsRepository>()),
      )
      ..registerLazySingleton<PushService>(
        () => PushService(
          registerToken: sl<RegisterDeviceToken>(),
          releaseToken: sl<ReleaseDeviceToken>(),
        ),
      )
      ..registerLazySingleton<UnreadBadgeCubit>(
        () => UnreadBadgeCubit(sl<GetUnreadCount>()),
      )
      // Pushes that arrive while the app is open, for screens that show what one may change.
      ..registerLazySingleton<PushArrivals>(PushArrivals.new)
      ..registerFactory<NotificationsCubit>(
        () => NotificationsCubit(
          sl<GetNotifications>(),
          sl<MarkNotificationRead>(),
          sl<MarkAllRead>(),
        ),
      )
      ..registerLazySingleton<GetPushPreferences>(
        () => GetPushPreferences(sl<NotificationsRepository>()),
      )
      ..registerLazySingleton<SetPushPreference>(
        () => SetPushPreference(sl<NotificationsRepository>()),
      )
      // Parameterised: the page is about one employee.
      ..registerFactoryParam<PushPreferencesCubit, int, void>(
        (userId, _) => PushPreferencesCubit(
          userId: userId,
          getPreferences: sl<GetPushPreferences>(),
          setPreference: sl<SetPushPreference>(),
        ),
      );
  }

  /// Who works here, what jobs exist, and what each job may do.
  ///
  /// One repository for both halves, because they are one screenful of the business: a role
  /// exists to be given to somebody, and the only thing this app changes about a person is
  /// which roles they hold.
  static void _registerAccess() {
    sl
      ..registerLazySingleton<AccessRepository>(
        () => AccessRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetUsers>(() => GetUsers(sl<AccessRepository>()))
      ..registerLazySingleton<CreateUser>(
        () => CreateUser(sl<AccessRepository>()),
      )
      ..registerLazySingleton<GetUser>(() => GetUser(sl<AccessRepository>()))
      ..registerLazySingleton<UpdateUser>(
        () => UpdateUser(sl<AccessRepository>()),
      )
      ..registerLazySingleton<SetUserPassword>(
        () => SetUserPassword(sl<AccessRepository>()),
      )
      ..registerLazySingleton<SetEmployeeServicePrice>(
        () => SetEmployeeServicePrice(sl<AccessRepository>()),
      )
      ..registerLazySingleton<SetUserAutoSalary>(
        () => SetUserAutoSalary(sl<AccessRepository>()),
      )
      ..registerLazySingleton<SetUserSalary>(
        () => SetUserSalary(sl<AccessRepository>()),
      )
      ..registerLazySingleton<SetUserActivation>(
        () => SetUserActivation(sl<AccessRepository>()),
      )
      ..registerLazySingleton<ChangeUserPhoto>(
        () => ChangeUserPhoto(sl<AccessRepository>()),
      )
      ..registerLazySingleton<SyncUserRoles>(
        () => SyncUserRoles(sl<AccessRepository>()),
      )
      ..registerLazySingleton<GetRoles>(() => GetRoles(sl<AccessRepository>()))
      ..registerLazySingleton<GetRole>(() => GetRole(sl<AccessRepository>()))
      ..registerLazySingleton<CreateRole>(
        () => CreateRole(sl<AccessRepository>()),
      )
      ..registerLazySingleton<UpdateRole>(
        () => UpdateRole(sl<AccessRepository>()),
      )
      ..registerLazySingleton<DeleteRole>(
        () => DeleteRole(sl<AccessRepository>()),
      )
      ..registerLazySingleton<GetPermissions>(
        () => GetPermissions(sl<AccessRepository>()),
      )
      // Factories: each screen owns its Cubit and closes it on dispose.
      ..registerFactory<UsersCubit>(() => UsersCubit(getUsers: sl<GetUsers>()))
      // Factory: the form owns its Cubit and closes it on dispose. A singleton here would hand
      // the second employee the closed Cubit of the first.
      ..registerFactory<AddEmployeeCubit>(
        () => AddEmployeeCubit(
          getRoles: sl<GetRoles>(),
          createUser: sl<CreateUser>(),
        ),
      )
      ..registerFactory<RolesCubit>(
        () =>
            RolesCubit(getRoles: sl<GetRoles>(), deleteRole: sl<DeleteRole>()),
      )
      ..registerFactory<RoleFormCubit>(
        () => RoleFormCubit(
          getPermissions: sl<GetPermissions>(),
          createRole: sl<CreateRole>(),
          updateRole: sl<UpdateRole>(),
        ),
      )
      // Parameterised, like the customer's and the order's: the screen is *about* one role.
      ..registerFactoryParam<RoleDetailCubit, int, void>(
        (roleId, _) => RoleDetailCubit(
          roleId: roleId,
          getRole: sl<GetRole>(),
          getPermissions: sl<GetPermissions>(),
        ),
      )
      // Parameterised for the same reason as the role's: the screen is *about* one employee.
      ..registerFactoryParam<EmployeeDetailCubit, int, void>(
        (userId, _) => EmployeeDetailCubit(
          userId: userId,
          getUser: sl<GetUser>(),
          setPassword: sl<SetUserPassword>(),
          setServicePrice: sl<SetEmployeeServicePrice>(),
          setActivation: sl<SetUserActivation>(),
          setAutoSalary: sl<SetUserAutoSalary>(),
          changePhoto: sl<ChangeUserPhoto>(),
        ),
      )
      ..registerFactory<EmployeeFormCubit>(
        () => EmployeeFormCubit(
          updateUser: sl<UpdateUser>(),
          setSalary: sl<SetUserSalary>(),
        ),
      )
      // Two parameters, and both are needed at construction: which person, and which roles they
      // already hold. The second comes off the row that was tapped rather than from a second
      // request for an answer the list already carried.
      ..registerFactoryParam<UserRolesCubit, int, Set<String>>(
        (userId, initialRoles) => UserRolesCubit(
          userId: userId,
          initialRoles: initialRoles,
          getRoles: sl<GetRoles>(),
          syncUserRoles: sl<SyncUserRoles>(),
        ),
      );
  }

  /// Every record's history. One repository for every model — the API's log endpoints are one
  /// shape, and `AuditSubject` carries the only part that differs.
  ///
  /// No Cubit here: `ActivityLogCubit` is constructed by the screen, because it needs *which*
  /// record and a factory taking two parameters is a worse way to say that than a constructor.
  static void _registerAudit() {
    sl
      ..registerLazySingleton<AuditRepository>(
        () => AuditRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetActivityLog>(
        () => GetActivityLog(sl<AuditRepository>()),
      );
  }

  /// Signing in, and the stored session behind it.
  static void _registerAuth() {
    sl
      // Lazy singleton, not a factory: the splash screen and every future sign-out share one
      // repository, and it is stateless apart from the token store it already shares.
      ..registerLazySingleton<AuthRepository>(
        () => AuthRepositoryImpl(
          sl<Dio>(),
          sl<TokenStorage>(),
          sl<Session>(),
          sl<PushService>(),
          sl<SettingsRepository>(),
        ),
      )
      ..registerLazySingleton<Login>(() => Login(sl<AuthRepository>()))
      ..registerLazySingleton<GetCurrentUser>(
        () => GetCurrentUser(sl<AuthRepository>()),
      )
      ..registerLazySingleton<Logout>(() => Logout(sl<AuthRepository>()))
      ..registerLazySingleton<ChangeMyPhoto>(
        () => ChangeMyPhoto(sl<AuthRepository>()),
      )
      ..registerLazySingleton<HasStoredSession>(
        () => HasStoredSession(sl<AuthRepository>()),
      )
      // Factory: the splash screen owns its Cubit. A singleton would keep the result of the
      // first check for the life of the process, which is exactly wrong for a screen whose
      // whole job is to check again.
      ..registerFactory<SplashCubit>(
        () => SplashCubit(
          hasStoredSession: sl<HasStoredSession>(),
          getCurrentUser: sl<GetCurrentUser>(),
          logout: sl<Logout>(),
        ),
      )
      // Factory: the login screen owns its Cubit and closes it on dispose, so a second visit
      // must not be handed the closed one from the first.
      ..registerFactory<LoginCubit>(() => LoginCubit(login: sl<Login>()))
      // Same reasoning, and it matters more here: the drawer that owns this is rebuilt every
      // time the shell is, and a singleton would be closed by the first one to be disposed.
      ..registerFactory<LogoutCubit>(() => LogoutCubit(logout: sl<Logout>()));
  }

  /// The map picker and the place search behind it.
  ///
  /// **The `Dio` here is a second client, and that is the one deliberate exception to "one Dio
  /// in the app".** Read that rule's reason before removing this: it exists so no request
  /// silently misses the bearer token. Here missing it is the *requirement* — the shared
  /// client's `AuthInterceptor` would hand this app's Sanctum token to a public geocoder that
  /// has no business holding it. No interceptors, its own base URL, and a real `User-Agent`,
  /// which the geocoder's policy requires and enforces with a 403.
  static void _registerLocation() {
    sl
      ..registerLazySingleton<Dio>(
        () => Dio(
          BaseOptions(
            baseUrl: AppConfig.geocoderBaseUrl,
            connectTimeout: AppConfig.connectTimeout,
            receiveTimeout: AppConfig.receiveTimeout,
            headers: {
              'User-Agent': AppConfig.mapUserAgent,
              'Accept': 'application/json',
            },
          ),
        ),
        instanceName: geocoderDio,
      )
      ..registerLazySingleton<GeocodingRepository>(
        () => GeocodingRepositoryImpl(sl<Dio>(instanceName: geocoderDio)),
      )
      ..registerLazySingleton<SearchPlaces>(
        () => SearchPlaces(sl<GeocodingRepository>()),
      )
      // Factory: the picker owns its Cubit and closes it on pop.
      ..registerFactory<PickLocationCubit>(
        () => PickLocationCubit(searchPlaces: sl<SearchPlaces>()),
      );
  }

  /// The home screen: who is signed in, and the counts it opens on.
  static void _registerHome() {
    sl
      // The endpoint landed, and this line is the only one that changed: the contract above it
      // and everything above that never knew the numbers were stand-ins.
      ..registerLazySingleton<HomeRepository>(
        () => HomeRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetHomeSummary>(
        () => GetHomeSummary(sl<HomeRepository>()),
      )
      // Factory: the home screen owns its Cubit and closes it on dispose.
      ..registerFactory<HomeCubit>(
        () => HomeCubit(
          getCurrentUser: sl<GetCurrentUser>(),
          getHomeSummary: sl<GetHomeSummary>(),
          changeMyPhoto: sl<ChangeMyPhoto>(),
        ),
      );
  }

  /// The investor's own screen. One repository, one use case, one Cubit — he has exactly one
  /// endpoint, and there is nothing else in the system he can reach.
  static void _registerInvestorPortal() {
    sl
      ..registerLazySingleton<InvestorPortalRepository>(
        () => InvestorPortalRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetInvestorPortfolio>(
        () => GetInvestorPortfolio(sl<InvestorPortalRepository>()),
      )
      // Factory: the screen owns its Cubit and closes it on dispose.
      ..registerFactory<InvestorPortalCubit>(
        () => InvestorPortalCubit(getPortfolio: sl<GetInvestorPortfolio>()),
      );
  }

  /// «محفظة العميل» — Docs/payments/CUSTOMER-WALLET.md. الـCubitان مقيّدان برقم العميل كبقية
  /// الشاشات المقيّدة؛ وسجلّ المحافظ بلا رقمٍ هو «المعاملات المالية».
  static void _registerWallet() {
    sl
      ..registerLazySingleton<WalletRepository>(() => WalletRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton<GetCustomerWallet>(() => GetCustomerWallet(sl<WalletRepository>()))
      ..registerLazySingleton<GetCustomerWalletEntries>(
        () => GetCustomerWalletEntries(sl<WalletRepository>()),
      )
      ..registerLazySingleton<TopUpCustomerWallet>(() => TopUpCustomerWallet(sl<WalletRepository>()))
      ..registerLazySingleton<AdjustCustomerWallet>(() => AdjustCustomerWallet(sl<WalletRepository>()))
      ..registerLazySingleton<ReverseCustomerWalletEntry>(
        () => ReverseCustomerWalletEntry(sl<WalletRepository>()),
      )
      ..registerFactoryParam<CustomerWalletCubit, int, void>(
        (customerId, _) => CustomerWalletCubit(
          customerId: customerId,
          getWallet: sl<GetCustomerWallet>(),
          topUp: sl<TopUpCustomerWallet>(),
          adjust: sl<AdjustCustomerWallet>(),
        ),
      )
      ..registerFactoryParam<WalletEntriesCubit, int?, void>(
        (customerId, _) => WalletEntriesCubit(
          customerId: customerId,
          getEntries: sl<GetCustomerWalletEntries>(),
          reverseEntry: sl<ReverseCustomerWalletEntry>(),
        ),
      );
  }

  /// «محفظة الموظف» — Docs/employees/EMPLOYEE-WALLET-DESIGN.md. رأسُ الشاشة مقيّدٌ برقم الموظف،
  /// والسجلُّ بما يُقرأ منه: محفظتُه، أو كل المحافظ، أو «محفظتي».
  static void _registerEmployeeWallet() {
    sl
      ..registerLazySingleton<EmployeeWalletRepository>(
        () => EmployeeWalletRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetEmployeeWallet>(
        () => GetEmployeeWallet(sl<EmployeeWalletRepository>()),
      )
      ..registerLazySingleton<GetMyWallet>(() => GetMyWallet(sl<EmployeeWalletRepository>()))
      ..registerLazySingleton<GetEmployeeWalletEntries>(
        () => GetEmployeeWalletEntries(sl<EmployeeWalletRepository>()),
      )
      ..registerLazySingleton<DepositToEmployeeWallet>(
        () => DepositToEmployeeWallet(sl<EmployeeWalletRepository>()),
      )
      ..registerLazySingleton<CreditEmployeeWallet>(
        () => CreditEmployeeWallet(sl<EmployeeWalletRepository>()),
      )
      ..registerLazySingleton<WithdrawFromEmployeeWallet>(
        () => WithdrawFromEmployeeWallet(sl<EmployeeWalletRepository>()),
      )
      ..registerLazySingleton<AdjustEmployeeWallet>(
        () => AdjustEmployeeWallet(sl<EmployeeWalletRepository>()),
      )
      ..registerLazySingleton<ReverseEmployeeWalletEntry>(
        () => ReverseEmployeeWalletEntry(sl<EmployeeWalletRepository>()),
      )
      ..registerFactoryParam<EmployeeWalletCubit, int, void>(
        (userId, _) => EmployeeWalletCubit(
          userId: userId,
          getWallet: sl<GetEmployeeWallet>(),
          deposit: sl<DepositToEmployeeWallet>(),
          credit: sl<CreditEmployeeWallet>(),
          withdraw: sl<WithdrawFromEmployeeWallet>(),
          adjust: sl<AdjustEmployeeWallet>(),
        ),
      )
      ..registerFactoryParam<EmployeeWalletEntriesCubit, EmployeeWalletLedger, void>(
        (ledger, _) => EmployeeWalletEntriesCubit(
          ledger: ledger,
          getEntries: sl<GetEmployeeWalletEntries>(),
          reverseEntry: sl<ReverseEmployeeWalletEntry>(),
        ),
      )
      ..registerFactory<MyWalletCubit>(() => MyWalletCubit(getWallet: sl<GetMyWallet>()))
      // The eye on the home card, kept per employee.
      ..registerLazySingleton<BalanceVisibilityRepository>(
        () => BalanceVisibilityRepositoryImpl(
          sl<SharedPreferences>(),
          () => sl<Session>().user?.id,
        ),
      )
      ..registerFactory<BalanceVisibilityCubit>(
        () => BalanceVisibilityCubit(repository: sl<BalanceVisibilityRepository>()),
      )
      ..registerLazySingleton<WithdrawalRequestRepository>(
        () => WithdrawalRequestRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetMyWithdrawalRequests>(
        () => GetMyWithdrawalRequests(sl<WithdrawalRequestRepository>()),
      )
      ..registerLazySingleton<SubmitWithdrawalRequest>(
        () => SubmitWithdrawalRequest(sl<WithdrawalRequestRepository>()),
      )
      ..registerLazySingleton<CancelWithdrawalRequest>(
        () => CancelWithdrawalRequest(sl<WithdrawalRequestRepository>()),
      )
      ..registerLazySingleton<SaveMyBankAccount>(
        () => SaveMyBankAccount(sl<WithdrawalRequestRepository>()),
      )
      ..registerLazySingleton<RemoveMyBankAccount>(
        () => RemoveMyBankAccount(sl<WithdrawalRequestRepository>()),
      )
      ..registerLazySingleton<GetWithdrawalQueue>(
        () => GetWithdrawalQueue(sl<WithdrawalRequestRepository>()),
      )
      ..registerLazySingleton<ApproveWithdrawalRequest>(
        () => ApproveWithdrawalRequest(sl<WithdrawalRequestRepository>()),
      )
      ..registerLazySingleton<RejectWithdrawalRequest>(
        () => RejectWithdrawalRequest(sl<WithdrawalRequestRepository>()),
      )
      ..registerFactory<WithdrawalActionCubit>(
        () => WithdrawalActionCubit(
          submit: sl<SubmitWithdrawalRequest>(),
          cancel: sl<CancelWithdrawalRequest>(),
          approve: sl<ApproveWithdrawalRequest>(),
          reject: sl<RejectWithdrawalRequest>(),
        ),
      )
      ..registerFactory<BankAccountCubit>(
        () => BankAccountCubit(save: sl<SaveMyBankAccount>(), remove: sl<RemoveMyBankAccount>()),
      )
      ..registerFactory<MyWithdrawalRequestsCubit>(
        () => MyWithdrawalRequestsCubit(getRequests: sl<GetMyWithdrawalRequests>()),
      )
      ..registerFactory<WithdrawalQueueCubit>(
        () => WithdrawalQueueCubit(getQueue: sl<GetWithdrawalQueue>()),
      )
      ..registerFactory<CreditCategoriesCubit>(
        () => CreditCategoriesCubit(getCategories: sl<GetExpenseCategories>()),
      );
  }

  /// «المدفوعات الإلكترونية» — شحن المحافظ عبر EzonePay، وطرقه، و«تحويل Ezone إلى المصرف».
  /// Docs/payments/CUSTOMER-WALLET.md §٥.
  static void _registerOnlinePayments() {
    sl
      ..registerLazySingleton<OnlinePaymentRepository>(() => OnlinePaymentRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton<GetPaymentIntents>(() => GetPaymentIntents(sl<OnlinePaymentRepository>()))
      ..registerLazySingleton<RecheckPaymentIntent>(() => RecheckPaymentIntent(sl<OnlinePaymentRepository>()))
      ..registerLazySingleton<GetOnlinePaymentMethods>(
        () => GetOnlinePaymentMethods(sl<OnlinePaymentRepository>()),
      )
      ..registerLazySingleton<UpdateOnlinePaymentMethod>(
        () => UpdateOnlinePaymentMethod(sl<OnlinePaymentRepository>()),
      )
      ..registerLazySingleton<RecordEzonePayout>(() => RecordEzonePayout(sl<OnlinePaymentRepository>()))
      ..registerFactory<OnlinePaymentsCubit>(
        () => OnlinePaymentsCubit(getIntents: sl<GetPaymentIntents>(), recheck: sl<RecheckPaymentIntent>()),
      )
      ..registerFactory<OnlinePaymentMethodsCubit>(
        () => OnlinePaymentMethodsCubit(
          getMethods: sl<GetOnlinePaymentMethods>(),
          updateMethod: sl<UpdateOnlinePaymentMethod>(),
        ),
      );
  }

  /// الحسابات والكاش — الحسابات وسجلّاتها، والمنتقيات التي يسألها كل نموذج دفع.
  static void _registerTreasury() {
    sl
      ..registerLazySingleton<TreasuryRepository>(() => TreasuryRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton<GetTreasuryAccounts>(() => GetTreasuryAccounts(sl<TreasuryRepository>()))
      ..registerLazySingleton<GetTreasuryAccount>(() => GetTreasuryAccount(sl<TreasuryRepository>()))
      ..registerLazySingleton<GetAccountMovements>(() => GetAccountMovements(sl<TreasuryRepository>()))
      // One object per app: it caches the parsed PDF fonts, like the order invoice.
      ..registerLazySingleton<SaveAccountStatementPdf>(
        () => SaveAccountStatementPdf(sl<GetAccountMovements>()),
      )
      ..registerLazySingleton<GetTreasuryExpenses>(() => GetTreasuryExpenses(sl<TreasuryRepository>()))
      ..registerLazySingleton<SaveTreasuryAccount>(() => SaveTreasuryAccount(sl<TreasuryRepository>()))
      ..registerLazySingleton<GetAccountOptions>(() => GetAccountOptions(sl<TreasuryRepository>()))
      ..registerLazySingleton<RecordTreasuryOperation>(
        () => RecordTreasuryOperation(sl<TreasuryRepository>()),
      )
      ..registerLazySingleton<ReverseTreasuryOperation>(
        () => ReverseTreasuryOperation(sl<TreasuryRepository>()),
      )
      ..registerLazySingleton<GetExpenseCategories>(() => GetExpenseCategories(sl<TreasuryRepository>()))
      ..registerLazySingleton<SaveExpenseCategory>(() => SaveExpenseCategory(sl<TreasuryRepository>()))
      ..registerLazySingleton<GetTreasurySettings>(() => GetTreasurySettings(sl<TreasuryRepository>()))
      ..registerLazySingleton<SaveTreasurySettings>(() => SaveTreasurySettings(sl<TreasuryRepository>()))
      ..registerLazySingleton<SetSettlesInto>(() => SetSettlesInto(sl<TreasuryRepository>()))
      ..registerLazySingleton<GetTreasuryOwnership>(() => GetTreasuryOwnership(sl<TreasuryRepository>()))
      ..registerLazySingleton<GetInventoryValue>(() => GetInventoryValue(sl<TreasuryRepository>()))
      ..registerLazySingleton<GetPurchaseOrderPayments>(
        () => GetPurchaseOrderPayments(sl<TreasuryRepository>()),
      )
      ..registerLazySingleton<PayVendor>(() => PayVendor(sl<TreasuryRepository>()))
      ..registerLazySingleton<RefundFromVendor>(() => RefundFromVendor(sl<TreasuryRepository>()))
      ..registerLazySingleton<ReverseVendorPayment>(() => ReverseVendorPayment(sl<TreasuryRepository>()))
      ..registerLazySingleton<GetVendorAccount>(() => GetVendorAccount(sl<TreasuryRepository>()))
      ..registerLazySingleton<CreditVendor>(() => CreditVendor(sl<TreasuryRepository>()))
      ..registerLazySingleton<CountOldOrderAsDebt>(() => CountOldOrderAsDebt(sl<TreasuryRepository>()))
      ..registerLazySingleton<ReorderTreasuryAccounts>(
        () => ReorderTreasuryAccounts(sl<TreasuryRepository>()),
      );
  }

  /// The staff side: the people whose money finances stock, and the deals it finances.
  /// الصندوق الاستثماري — قيمتُه وفتراتُه.
  static void _registerInvestmentFund() {
    sl
      ..registerLazySingleton<InvestmentFundRepository>(
        () => InvestmentFundRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetFundStanding>(
        () => GetFundStanding(sl<InvestmentFundRepository>()),
      )
      ..registerLazySingleton<OpenFundPeriod>(
        () => OpenFundPeriod(sl<InvestmentFundRepository>()),
      )
      ..registerLazySingleton<GetFundPeriods>(
        () => GetFundPeriods(sl<InvestmentFundRepository>()),
      )
      ..registerLazySingleton<GetPeriodOrders>(
        () => GetPeriodOrders(sl<InvestmentFundRepository>()),
      )
      ..registerLazySingleton<DepositCapital>(
        () => DepositCapital(sl<InvestmentFundRepository>()),
      )
      ..registerLazySingleton<WithdrawCapital>(
        () => WithdrawCapital(sl<InvestmentFundRepository>()),
      )
      ..registerLazySingleton<RecordFundExpense>(
        () => RecordFundExpense(sl<InvestmentFundRepository>()),
      )
      ..registerLazySingleton<GetFundPurchaseOrders>(
        () => GetFundPurchaseOrders(sl<InvestmentFundRepository>()),
      )
      ..registerLazySingleton<CloseFundPeriod>(
        () => CloseFundPeriod(sl<InvestmentFundRepository>()),
      )
      ..registerLazySingleton<BuyWithFund>(
        () => BuyWithFund(sl<InvestmentFundRepository>()),
      )
      // ما وراء كلّ بندٍ في اللوحة — قراءةٌ كلُّها، بعقدٍ منفصلٍ عن إدارة الصندوق.
      ..registerLazySingleton<FundBreakdownRepository>(
        () => FundBreakdownRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetFundCash>(() => GetFundCash(sl<FundBreakdownRepository>()))
      ..registerLazySingleton<GetFundOnOrder>(() => GetFundOnOrder(sl<FundBreakdownRepository>()))
      ..registerLazySingleton<GetFundShelf>(() => GetFundShelf(sl<FundBreakdownRepository>()))
      ..registerLazySingleton<GetFundGoodsOut>(
        () => GetFundGoodsOut(sl<FundBreakdownRepository>()),
      )
      ..registerLazySingleton<GetFundProfitOwed>(
        () => GetFundProfitOwed(sl<FundBreakdownRepository>()),
      )
      // مصاريفُ الفترة — تبويبٌ في شاشة الفترة، وعكسُ المصروف منه.
      ..registerLazySingleton<PeriodExpensesRepository>(
        () => PeriodExpensesRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetPeriodExpenses>(
        () => GetPeriodExpenses(sl<PeriodExpensesRepository>()),
      )
      ..registerLazySingleton<ReverseFundExpense>(
        () => ReverseFundExpense(sl<PeriodExpensesRepository>()),
      )
      // «مصاريف الصندوق» — كلُّها بجانب فتراتها، من بابٍ على اللوحة.
      ..registerLazySingleton<GetFundExpenses>(
        () => GetFundExpenses(sl<PeriodExpensesRepository>()),
      );
  }

  /// إعدادات الاستثمار — أربعُ مددٍ ونسبة، على نقطةٍ واحدة تُقرأ وتُكتب.
  static void _registerInvestmentSettings() {
    sl
      ..registerLazySingleton<InvestmentSettingsRepository>(
        () => InvestmentSettingsRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetInvestmentSettings>(
        () => GetInvestmentSettings(sl<InvestmentSettingsRepository>()),
      )
      ..registerLazySingleton<UpdateInvestmentSettings>(
        () => UpdateInvestmentSettings(sl<InvestmentSettingsRepository>()),
      );
  }

  /// «رسائل الزبائن» — the wording of the ready and return messages staff copy.
  static void _registerCustomerMessages() {
    sl
      ..registerLazySingleton<CustomerMessagesRepository>(
        () => CustomerMessagesRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetCustomerMessages>(
        () => GetCustomerMessages(sl<CustomerMessagesRepository>()),
      )
      ..registerLazySingleton<UpdateCustomerMessages>(
        () => UpdateCustomerMessages(sl<CustomerMessagesRepository>()),
      );
  }

  static void _registerInvestors() {
    sl
      ..registerLazySingleton<InvestorRepository>(
        () => InvestorRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetInvestors>(() => GetInvestors(sl<InvestorRepository>()))
      ..registerLazySingleton<GetInvestor>(() => GetInvestor(sl<InvestorRepository>()))
      ..registerLazySingleton<CreateInvestor>(() => CreateInvestor(sl<InvestorRepository>()))
      ..registerLazySingleton<RecordWalletEntry>(
        () => RecordWalletEntry(sl<InvestorRepository>()),
      )
      ..registerLazySingleton<SetAutoReinvest>(() => SetAutoReinvest(sl<InvestorRepository>()))
      ..registerLazySingleton<GetInvestorDeals>(() => GetInvestorDeals(sl<InvestorRepository>()))
      ..registerLazySingleton<GetInvestorDeal>(() => GetInvestorDeal(sl<InvestorRepository>()))
      ..registerLazySingleton<GetDealOrders>(() => GetDealOrders(sl<InvestorRepository>()))
      ..registerLazySingleton<GetOrderInvestorShares>(
        () => GetOrderInvestorShares(sl<InvestorRepository>()),
      )
      ..registerLazySingleton<FundPurchaseOrder>(
        () => FundPurchaseOrder(sl<InvestorRepository>()),
      )
      ..registerLazySingleton<ChangeDealState>(() => ChangeDealState(sl<InvestorRepository>()))
      ..registerLazySingleton<RecordDealExpense>(
        () => RecordDealExpense(sl<InvestorRepository>()),
      )
      ..registerLazySingleton<GetInvestorStatement>(
        () => GetInvestorStatement(sl<InvestorRepository>()),
      )
      ..registerLazySingleton<ReverseWalletEntry>(
        () => ReverseWalletEntry(sl<InvestorRepository>()),
      )
      ..registerLazySingleton<GetProfitSources>(() => GetProfitSources(sl<InvestorRepository>()))
      // Factories: each screen owns its Cubit and closes it on dispose.
      ..registerFactory<InvestorsCubit>(() => InvestorsCubit(getInvestors: sl<GetInvestors>()))
      ..registerFactory<DealsCubit>(() => DealsCubit(getDeals: sl<GetInvestorDeals>()))
      ..registerFactory<InvestorDetailCubit>(
        () => InvestorDetailCubit(
          getInvestor: sl<GetInvestor>(),
          recordWalletEntry: sl<RecordWalletEntry>(),
          setAutoReinvest: sl<SetAutoReinvest>(),
        ),
      )
      ..registerFactory<InvestorStatementCubit>(
        () => InvestorStatementCubit(
          getStatement: sl<GetInvestorStatement>(),
          reverseEntry: sl<ReverseWalletEntry>(),
        ),
      )
      ..registerFactory<OrderInvestorSharesCubit>(
        () => OrderInvestorSharesCubit(getShares: sl<GetOrderInvestorShares>()),
      )
      ..registerFactory<ProfitSourcesCubit>(
        () => ProfitSourcesCubit(getSources: sl<GetProfitSources>()),
      )
      ..registerFactory<DealOrdersCubit>(
        () => DealOrdersCubit(getOrders: sl<GetDealOrders>()),
      )
      ..registerFactory<DealDetailCubit>(
        () => DealDetailCubit(
          getDeal: sl<GetInvestorDeal>(),
          changeState: sl<ChangeDealState>(),
          recordExpense: sl<RecordDealExpense>(),
        ),
      );
  }

  /// The catalogue — products, their sizes and their price breaks.
  static void _registerProducts() {
    sl
      ..registerLazySingleton<ProductRepository>(
        () => ProductRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetProducts>(
        () => GetProducts(sl<ProductRepository>()),
      )
      ..registerLazySingleton<GetProduct>(
        () => GetProduct(sl<ProductRepository>()),
      )
      ..registerLazySingleton<SaveProduct>(
        () => SaveProduct(sl<ProductRepository>()),
      )
      // Registered with the catalogue rather than with orders, where its only caller lives: it
      // asks the *product* what a quantity costs, and an order is simply the first screen to
      // need the answer.
      ..registerLazySingleton<GetPriceQuote>(
        () => GetPriceQuote(sl<ProductRepository>()),
      )
      // Factory: the catalogue screen owns its Cubit and closes it on dispose.
      ..registerFactory<ProductsCubit>(
        () => ProductsCubit(getProducts: sl<GetProducts>()),
      )
      // Parameterised, like the customer's and the order's: the detail screen is *about* one
      // product, so the id is a construction argument rather than something the Cubit is told
      // afterwards and might be asked for twice with two different answers.
      ..registerFactoryParam<ProductDetailCubit, int, void>(
        (productId, _) => ProductDetailCubit(
          productId: productId,
          getProduct: sl<GetProduct>(),
          archiveProduct: sl<ArchiveProduct>(),
        ),
      )
      // «أرشيف المنتجات» — see Docs/products/PRODUCT-ARCHIVE.md.
      ..registerLazySingleton<ArchiveProduct>(
        () => ArchiveProduct(sl<ProductRepository>()),
      )
      ..registerLazySingleton<RestoreProduct>(
        () => RestoreProduct(sl<ProductRepository>()),
      )
      ..registerLazySingleton<GetArchivedProducts>(
        () => GetArchivedProducts(sl<ProductRepository>()),
      )
      ..registerFactory<ArchivedProductsCubit>(
        () => ArchivedProductsCubit(
          getArchivedProducts: sl<GetArchivedProducts>(),
          restoreProduct: sl<RestoreProduct>(),
        ),
      )
      ..registerLazySingleton<UploadProductImage>(
        () => UploadProductImage(sl<ProductRepository>()),
      )
      ..registerLazySingleton<SetPrimaryProductImage>(
        () => SetPrimaryProductImage(sl<ProductRepository>()),
      )
      ..registerLazySingleton<DeleteProductImage>(
        () => DeleteProductImage(sl<ProductRepository>()),
      )
      // Parameterised for the reason the detail Cubit is: the screen is about one product's
      // photographs. It reads through `GetProduct` because the API registers no listing
      // endpoint for images — they travel inside the product.
      ..registerFactoryParam<ProductImagesCubit, int, void>(
        (productId, _) => ProductImagesCubit(
          productId: productId,
          getProduct: sl<GetProduct>(),
          uploadImage: sl<UploadProductImage>(),
          setPrimary: sl<SetPrimaryProductImage>(),
          deleteImage: sl<DeleteProductImage>(),
        ),
      )
      ..registerFactory<SaveProductCubit>(
        () => SaveProductCubit(saveProduct: sl<SaveProduct>()),
      );
  }

  /// The print schedule — the data layer. Its Cubits arrive with its screens.
  static void _registerPrintSchedule() {
    sl
      ..registerLazySingleton<PrintScheduleRepository>(
        () => PrintScheduleRepositoryImpl(sl<Dio>(), sl<RealtimeClient>()),
      )
      ..registerLazySingleton<GetActivePrintSchedule>(
        () => GetActivePrintSchedule(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<GetPrintSchedule>(
        () => GetPrintSchedule(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<GetPastPrintSchedules>(
        () => GetPastPrintSchedules(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<GetPrintScheduleCandidates>(
        () => GetPrintScheduleCandidates(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<CreatePrintSchedule>(
        () => CreatePrintSchedule(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<AddOrdersToPrintSchedule>(
        () => AddOrdersToPrintSchedule(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<RemovePrintScheduleEntry>(
        () => RemovePrintScheduleEntry(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<ReorderPrintSchedule>(
        () => ReorderPrintSchedule(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<RollOverPrintSchedule>(
        () => RollOverPrintSchedule(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<ClosePrintSchedule>(
        () => ClosePrintSchedule(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<WatchPrintSchedule>(
        () => WatchPrintSchedule(sl<PrintScheduleRepository>()),
      )
      ..registerLazySingleton<PrintScheduleLiveResumed>(
        () => PrintScheduleLiveResumed(sl<PrintScheduleRepository>()),
      )
      ..registerFactory<PastPrintSchedulesCubit>(
        () => PastPrintSchedulesCubit(getPast: sl<GetPastPrintSchedules>()),
      )
      // One per screen, with the schedule's id as `param1` (null for the active one).
      ..registerFactoryParam<PrintScheduleCubit, int?, void>(
        (id, _) => PrintScheduleCubit(
          id: id,
          getActive: sl<GetActivePrintSchedule>(),
          getSchedule: sl<GetPrintSchedule>(),
          watch: sl<WatchPrintSchedule>(),
          liveResumed: sl<PrintScheduleLiveResumed>(),
          removeEntry: sl<RemovePrintScheduleEntry>(),
          reorder: sl<ReorderPrintSchedule>(),
          rollOverSchedule: sl<RollOverPrintSchedule>(),
          closeSchedule: sl<ClosePrintSchedule>(),
        ),
      )
      // One per pick page, told where it was opened from.
      ..registerFactoryParam<PrintSchedulePickCubit, PickSource, void>(
        (source, _) => PrintSchedulePickCubit(
          source: source,
          getCandidates: sl<GetPrintScheduleCandidates>(),
          getActive: sl<GetActivePrintSchedule>(),
          create: sl<CreatePrintSchedule>(),
          add: sl<AddOrdersToPrintSchedule>(),
          rollOver: sl<RollOverPrintSchedule>(),
        ),
      );
  }

  /// Order bundles — the data layer and the bundle page's Cubit.
  static void _registerOrderBundles() {
    sl
      ..registerLazySingleton<OrderBundleRepository>(
        () => OrderBundleRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetOrderBundles>(
        () => GetOrderBundles(sl<OrderBundleRepository>()),
      )
      ..registerLazySingleton<GetOrderBundle>(() => GetOrderBundle(sl<OrderBundleRepository>()))
      ..registerLazySingleton<CreateOrderBundle>(
        () => CreateOrderBundle(sl<OrderBundleRepository>()),
      )
      ..registerLazySingleton<AddOrdersToBundle>(
        () => AddOrdersToBundle(sl<OrderBundleRepository>()),
      )
      ..registerLazySingleton<AttachOrdersToBundle>(
        () => AttachOrdersToBundle(sl<OrderBundleRepository>()),
      )
      ..registerLazySingleton<DetachOrderFromBundle>(
        () => DetachOrderFromBundle(sl<OrderBundleRepository>()),
      )
      ..registerLazySingleton<UpdateOrderBundleNotes>(
        () => UpdateOrderBundleNotes(sl<OrderBundleRepository>()),
      )
      ..registerLazySingleton<DeleteOrderBundle>(
        () => DeleteOrderBundle(sl<OrderBundleRepository>()),
      )
      ..registerFactoryParam<OrderBundlesCubit, int?, void>(
        (customerId, _) =>
            OrderBundlesCubit(getBundles: sl<GetOrderBundles>(), customerId: customerId),
      )
      ..registerFactoryParam<OrderBundleCubit, int, void>(
        (bundleId, _) => OrderBundleCubit(
          bundleId: bundleId,
          getBundle: sl<GetOrderBundle>(),
          attachOrders: sl<AttachOrdersToBundle>(),
          detachOrder: sl<DetachOrderFromBundle>(),
          updateNotes: sl<UpdateOrderBundleNotes>(),
          deleteBundle: sl<DeleteOrderBundle>(),
          lodgeTogether: sl<LodgeOrdersTogether>(),
          getOrders: sl<GetOrders>(),
        ),
      );
  }

  /// Orders — the workshop's whole workflow.
  ///
  /// The status machine's rules are not registered here and are not in this app at all: the
  /// server sends each order's legal moves with the order, already narrowed to what the
  /// signed-in user may do. A copy of that map in Dart would be a second source of truth that
  /// nothing keeps honest.
  static void _registerOrders() {
    sl
      ..registerLazySingleton<OrderRepository>(
        () => OrderRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetOrders>(() => GetOrders(sl<OrderRepository>()))
      ..registerLazySingleton<GetOrderCounts>(
        () => GetOrderCounts(sl<OrderRepository>()),
      )
      // الأرشيف's two sources. **Subclasses of the pair above rather than a second pair beside
      // it**, so [ArchivedOrdersCubit] can be [OrdersCubit] with nothing but its `belongs`
      // changed — the archive is the orders screen reading a different route, and expressing
      // that as a substituted source is what keeps the six filter axes from being written
      // twice. See [GetArchivedOrders].
      ..registerLazySingleton<GetArchivedOrders>(
        () => GetArchivedOrders(sl<OrderRepository>()),
      )
      ..registerLazySingleton<GetArchivedOrderCounts>(
        () => GetArchivedOrderCounts(sl<OrderRepository>()),
      )
      // Archiving an order and taking it back. Two use cases and two grants, because a business
      // may reasonably trust a role with exactly one of them — and because the restore is the
      // heavier act: it draws stock again, at today's cost.
      ..registerLazySingleton<DeleteOrder>(() => DeleteOrder(sl<OrderRepository>()))
      ..registerLazySingleton<RestoreOrder>(() => RestoreOrder(sl<OrderRepository>()))
      ..registerLazySingleton<GetOrder>(() => GetOrder(sl<OrderRepository>()))
      ..registerLazySingleton<GetOrderTickets>(() => GetOrderTickets(sl<OrderRepository>()))
      // No repository: the invoice is the order the screen already has, drawn. Registered all
      // the same so it is one object per app — it caches the two parsed TrueType faces the PDF
      // embeds, and parsing those per invoice is what makes a share sheet feel slow.
      ..registerLazySingleton<SaveOrderInvoicePdf>(SaveOrderInvoicePdf.new)
      ..registerLazySingleton<TakeOrder>(() => TakeOrder(sl<OrderRepository>()))
      ..registerLazySingleton<TakeOrderBundle>(
        () => TakeOrderBundle(
          createBundle: sl<CreateOrderBundle>(),
          addOrders: sl<AddOrdersToBundle>(),
        ),
      )
      ..registerLazySingleton<UpdateOrderInvoice>(
        () => UpdateOrderInvoice(sl<OrderRepository>()),
      )
      ..registerLazySingleton<ChangeOrderStatus>(
        () => ChangeOrderStatus(sl<OrderRepository>()),
      )
      // «تراجع عن الحالة». Its own use cases rather than an arm of ChangeOrderStatus: the
      // server treats it as the undo of a recorded move rather than a move on the map, and it
      // takes no destination — see [UndoOrderStatus].
      ..registerLazySingleton<PreviewStatusUndo>(
        () => PreviewStatusUndo(sl<OrderRepository>()),
      )
      ..registerLazySingleton<UndoOrderStatus>(
        () => UndoOrderStatus(sl<OrderRepository>()),
      )
      ..registerLazySingleton<SetOrderShortages>(
        () => SetOrderShortages(sl<OrderRepository>()),
      )
      // «تم إرسال رسالة الجاهزية للزبون» — a use case rather than a Cubit for the reason
      // RecordScrapLoss is one: the switch asks, sends, and redraws from what came back.
      ..registerLazySingleton<ConfirmDepositReceipt>(
        () => ConfirmDepositReceipt(sl<OrderRepository>()),
      )
      ..registerLazySingleton<ConfirmReadyMessage>(
        () => ConfirmReadyMessage(sl<OrderRepository>()),
      )
      ..registerLazySingleton<ConfirmReturnMessage>(
        () => ConfirmReturnMessage(sl<OrderRepository>()),
      )
      ..registerLazySingleton<ConfirmVendorMessage>(
        () => ConfirmVendorMessage(sl<OrderRepository>()),
      )
      // «التوصيل على: المستلم / علينا» — a use case for the reason the two above are: the sheet
      // asks, sends, and the order redraws from what came back.
      ..registerLazySingleton<ChangeDeliveryPayer>(
        () => ChangeDeliveryPayer(sl<OrderRepository>()),
      )
      // «طلبية تعويض» on an order already taken — the same shape: a sheet asks, the order
      // redraws from the answer.
      ..registerLazySingleton<ChangeOrderCompensation>(
        () => ChangeOrderCompensation(sl<OrderRepository>()),
      )
      // «أجرة التصميم» — the same shape: the amount sheet asks, the order redraws from the
      // answer. Docs/orders/ORDER-DESIGN-FEE.md.
      ..registerLazySingleton<SetOrderDesignFee>(
        () => SetOrderDesignFee(sl<OrderRepository>()),
      )
      // Spoiled stock, written off against the line that was being printed. A use case rather
      // than a Cubit because there is no state to hold: the sheet asks twice and pops.
      ..registerLazySingleton<RecordScrapLoss>(
        () => RecordScrapLoss(sl<OrderRepository>()),
      )
      // The vendor's cost for a line that went past «جاهزة» without one — asked once, sent, and
      // the order redrawn from what came back.
      ..registerLazySingleton<RecordVendorCost>(
        () => RecordVendorCost(sl<OrderRepository>()),
      )
      ..registerLazySingleton<AddOrderDesign>(
        () => AddOrderDesign(sl<OrderRepository>()),
      )
      ..registerLazySingleton<ReviewOrderDesign>(
        () => ReviewOrderDesign(sl<OrderRepository>()),
      )
      ..registerLazySingleton<UpdateOrderDesignColors>(
        () => UpdateOrderDesignColors(sl<OrderRepository>()),
      )
      // Handing an order to Nawris. Its own repository for the same reason the payments one is
      // separate: `carrier.manage` is a different grant from `orders.manage`, and the routes sit
      // under `/carrier` rather than under the order.
      ..registerLazySingleton<CarrierRepository>(
        () => CarrierRepositoryImpl(sl<Dio>()),
      )
      // A use case rather than a Cubit, for the reason RecordScrapLoss is one: the menu item
      // asks, sends, and shows what came back — there is no state left over to hold.
      ..registerLazySingleton<LodgeOrder>(() => LodgeOrder(sl<CarrierRepository>()))
      ..registerLazySingleton<LodgeOrdersTogether>(
        () => LodgeOrdersTogether(sl<CarrierRepository>()),
      )
      ..registerLazySingleton<ResendCarrierShipment>(
        () => ResendCarrierShipment(sl<CarrierRepository>()),
      )
      // The two ways back out: one tells Nawris, one deliberately does not.
      ..registerLazySingleton<DeleteCarrierShipment>(
        () => DeleteCarrierShipment(sl<CarrierRepository>()),
      )
      ..registerLazySingleton<UnlinkCarrierShipment>(
        () => UnlinkCarrierShipment(sl<CarrierRepository>()),
      )
      // The red line's retry: the order's money to Nawris again, after they refused it.
      ..registerLazySingleton<SyncCarrierMoney>(() => SyncCarrierMoney(sl<CarrierRepository>()))
      // تقرير النورس: من الملف إلى الدفعة، والدفعات السابقة.
      ..registerLazySingleton<PreviewNawrisSettlement>(
        () => PreviewNawrisSettlement(sl<CarrierRepository>()),
      )
      ..registerLazySingleton<ImportNawrisSettlement>(
        () => ImportNawrisSettlement(sl<CarrierRepository>()),
      )
      ..registerLazySingleton<GetNawrisSettlementImports>(
        () => GetNawrisSettlementImports(sl<CarrierRepository>()),
      )
      ..registerLazySingleton<GetNawrisSettlementImport>(
        () => GetNawrisSettlementImport(sl<CarrierRepository>()),
      )
      ..registerLazySingleton<DownloadNawrisSettlementTemplate>(
        () => DownloadNawrisSettlementTemplate(sl<CarrierRepository>()),
      )
      ..registerLazySingleton<GetNawrisGeographyRuns>(() => GetNawrisGeographyRuns(sl<CarrierRepository>()))
      ..registerLazySingleton<GetNawrisGeographyRun>(() => GetNawrisGeographyRun(sl<CarrierRepository>()))
      ..registerLazySingleton<SyncNawrisGeography>(() => SyncNawrisGeography(sl<CarrierRepository>()))
      ..registerLazySingleton<GetNawrisGeographyChanges>(() => GetNawrisGeographyChanges(sl<CarrierRepository>()))
      ..registerLazySingleton<ApproveNawrisGeographyChange>(() => ApproveNawrisGeographyChange(sl<CarrierRepository>()))
      ..registerLazySingleton<RejectNawrisGeographyChange>(() => RejectNawrisGeographyChange(sl<CarrierRepository>()))
      ..registerLazySingleton<RejectNawrisNewAreas>(() => RejectNawrisNewAreas(sl<CarrierRepository>()))
      ..registerLazySingleton<GetNawrisGeographyChangeOrders>(() => GetNawrisGeographyChangeOrders(sl<CarrierRepository>()))
      ..registerFactory<NawrisGeographyCubit>(
        () => NawrisGeographyCubit(
          getRuns: sl<GetNawrisGeographyRuns>(),
          getRun: sl<GetNawrisGeographyRun>(),
          sync: sl<SyncNawrisGeography>(),
          getChanges: sl<GetNawrisGeographyChanges>(),
          approve: sl<ApproveNawrisGeographyChange>(),
          reject: sl<RejectNawrisGeographyChange>(),
          rejectNewAreas: sl<RejectNawrisNewAreas>(),
        ),
      )
      ..registerFactory<NawrisSettlementCubit>(
        () => NawrisSettlementCubit(
          preview: sl<PreviewNawrisSettlement>(),
          import: sl<ImportNawrisSettlement>(),
        ),
      )
      ..registerFactory<NawrisSettlementImportsCubit>(
        () => NawrisSettlementImportsCubit(getImports: sl<GetNawrisSettlementImports>()),
      )
      ..registerFactory<NawrisSettlementImportCubit>(
        () => NawrisSettlementImportCubit(getImport: sl<GetNawrisSettlementImport>()),
      )
      // An order's money. Its own repository rather than four more methods on the one above,
      // because it is guarded by its own permissions: a screen allowed to read an order is not
      // thereby allowed to read what the customer has paid.
      ..registerLazySingleton<OrderPaymentRepository>(
        () => OrderPaymentRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetOrderLedger>(
        () => GetOrderLedger(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<RecordOrderPayment>(
        () => RecordOrderPayment(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<RefundOrderPayment>(
        () => RefundOrderPayment(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<ReverseOrderPayment>(
        () => ReverseOrderPayment(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<WriteOffOrderBalance>(
        () => WriteOffOrderBalance(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<PayOrderFromWallet>(
        () => PayOrderFromWallet(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<ReviewOrderPayment>(
        () => ReviewOrderPayment(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<GetPaymentReviewQueue>(
        () => GetPaymentReviewQueue(sl<OrderPaymentRepository>()),
      )
      // «بانتظار المراجعة» في «مراجعة وتسوية الدفعات» — الصفحة تملك الـCubit وتغلقه.
      ..registerFactory<PaymentReviewQueueCubit>(
        () => PaymentReviewQueueCubit(
          getQueue: sl<GetPaymentReviewQueue>(),
          getOptions: sl<GetPaymentFilterOptions>(),
          reviewPayment: sl<ReviewOrderPayment>(),
        ),
      )
      // «تسوية دفعة» — TREASURY-DESIGN §٢٣.
      ..registerLazySingleton<GetPaymentSettlementQueue>(
        () => GetPaymentSettlementQueue(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<GetSettlementAccounts>(
        () => GetSettlementAccounts(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<GetPaymentFilterOptions>(
        () => GetPaymentFilterOptions(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<SettleOrderPayments>(
        () => SettleOrderPayments(sl<OrderPaymentRepository>()),
      )
      ..registerLazySingleton<UnsettleOrderPayment>(
        () => UnsettleOrderPayment(sl<OrderPaymentRepository>()),
      )
      // Parameterised on which list: each tab of the page owns one and closes it on dispose.
      ..registerFactoryParam<PaymentSettlementCubit, SettlementState, void>(
        (tab, _) => PaymentSettlementCubit(
          getQueue: sl<GetPaymentSettlementQueue>(),
          getOptions: sl<GetPaymentFilterOptions>(),
          getAccounts: sl<GetSettlementAccounts>(),
          settlePayments: sl<SettleOrderPayments>(),
          unsettlePayment: sl<UnsettleOrderPayment>(),
          tab: tab,
        ),
      )
      // Factory: the list screen owns its Cubit and closes it on dispose.
      // Parameterised on the question it answers: this screen is *about* one filter, so it is
      // a construction argument rather than something the Cubit is told afterwards.
      ..registerFactoryParam<FilteredOrdersCubit, OrdersFilter, void>(
        (filter, _) =>
            FilteredOrdersCubit(getOrders: sl<GetOrders>(), filter: filter),
      )
      ..registerFactory<OrdersCubit>(
        () => OrdersCubit(
          getOrders: sl<GetOrders>(),
          getCounts: sl<GetOrderCounts>(),
        ),
      )
      // The same Cubit over the archive's two sources. A factory like its parent, because the
      // screen owns it and closes it — and closing it disposes the counts notifier.
      ..registerFactory<ArchivedOrdersCubit>(
        () => ArchivedOrdersCubit(
          getOrders: sl<GetArchivedOrders>(),
          getCounts: sl<GetArchivedOrderCounts>(),
        ),
      )
      // Parameterised, like the customer's: the detail screen is *about* one order, so the id
      // is a construction argument rather than something the Cubit is told afterwards.
      // Parameterised on the order itself: the sheet is seeded from what the screen already
      // has, so opening it costs no round trip.
      ..registerFactoryParam<OrderInvoiceCubit, Order, void>(
        (order, _) => OrderInvoiceCubit(
          order: order,
          updateInvoice: sl<UpdateOrderInvoice>(),
        ),
      )
      // "Manage order lines", opened on the `manage_lines` its screen just read.
      ..registerFactoryParam<ManageOrderCubit, Order, void>(
        (order, _) => ManageOrderCubit(order: order, repository: sl<OrderRepository>()),
      )
      // Parameterised on the order's id, like the detail Cubit beside it and for the same
      // reason: this one is *about* one order's ledger, and a singleton would close on the
      // first order and leave every one after it emitting into a dead stream.
      ..registerFactoryParam<OrderPaymentsCubit, int, void>(
        (orderId, _) => OrderPaymentsCubit(
          orderId: orderId,
          getLedger: sl<GetOrderLedger>(),
          recordPayment: sl<RecordOrderPayment>(),
          refundPayment: sl<RefundOrderPayment>(),
          reversePayment: sl<ReverseOrderPayment>(),
          writeOffBalance: sl<WriteOffOrderBalance>(),
          reviewPayment: sl<ReviewOrderPayment>(),
          getSettlementAccounts: sl<GetSettlementAccounts>(),
          settlePayments: sl<SettleOrderPayments>(),
          unsettlePayment: sl<UnsettleOrderPayment>(),
          payFromWallet: sl<PayOrderFromWallet>(),
        ),
      )
      ..registerFactoryParam<OrderDetailCubit, int, void>(
        (orderId, _) => OrderDetailCubit(
          orderId: orderId,
          getOrder: sl<GetOrder>(),
          addDesign: sl<AddOrderDesign>(),
          reviewDesign: sl<ReviewOrderDesign>(),
          previewStatusUndo: sl<PreviewStatusUndo>(),
          undoOrderStatus: sl<UndoOrderStatus>(),
          // Both here rather than on a Cubit of the archive's own, for the reason the undo is:
          // the answer to either *is* the order, so the screen that has to redraw it is the one
          // that should hold the call.
          deleteOrder: sl<DeleteOrder>(),
          restoreOrder: sl<RestoreOrder>(),
          confirmReadyMessage: sl<ConfirmReadyMessage>(),
          confirmReturnMessage: sl<ConfirmReturnMessage>(),
          confirmVendorMessage: sl<ConfirmVendorMessage>(),
          confirmDepositReceipt: sl<ConfirmDepositReceipt>(),
          changeDeliveryPayer: sl<ChangeDeliveryPayer>(),
          changeCompensation: sl<ChangeOrderCompensation>(),
          setDesignFee: sl<SetOrderDesignFee>(),
          getBundles: sl<GetOrderBundles>(),
          createBundle: sl<CreateOrderBundle>(),
          attachToBundle: sl<AttachOrdersToBundle>(),
          detachFromBundle: sl<DetachOrderFromBundle>(),
        ),
      )
      ..registerFactory<OrderTicketsCubit>(
        () => OrderTicketsCubit(getTickets: sl<GetOrderTickets>()),
      )
      // The move screen fetches the order itself rather than being handed one: it is reachable
      // by deep link, and a screen that only works when another filled its hands has a hidden
      // precondition.
      ..registerFactoryParam<OrderStatusCubit, int, void>(
        (orderId, _) => OrderStatusCubit(
          orderId: orderId,
          getOrder: sl<GetOrder>(),
          changeStatus: sl<ChangeOrderStatus>(),
          // The two lists the app manages itself, so the form can answer the fields whose
          // answer is never in doubt: the main store, and the carrier when there is only one.
          getWarehouses: sl<GetWarehouses>(),
          getShippingCompanies: sl<GetShippingCompanies>(),
        ),
      )
      // Parameterised by the *customer*, not by an order — there is no order yet, and the
      // customer is the one thing the form must not be able to change.
      ..registerFactoryParam<TakeOrderCubit, int, void>(
        (customerId, _) => TakeOrderCubit(
          takeOrder: sl<TakeOrder>(),
          customerId: customerId,
          takeOrderBundle: sl<TakeOrderBundle>(),
          getBundles: sl<GetOrderBundles>(),
          getBundle: sl<GetOrderBundle>(),
        ),
      )
      // One per line being edited, not one per screen — hence a factory.
      ..registerFactory<LineQuoteCubit>(
        () => LineQuoteCubit(getPriceQuote: sl<GetPriceQuote>()),
      )
      // «طلب فوري» — INSTANT-ORDERS-PLAN.md. Parameterised by the order being edited, or null
      // for a new sale.
      ..registerLazySingleton<InstantOrderRepository>(
        () => InstantOrderRepositoryImpl(sl<Dio>()),
      )
      ..registerFactoryParam<InstantOrderCubit, Order?, void>(
        (editing, _) => InstantOrderCubit(
          repository: sl<InstantOrderRepository>(),
          editing: editing,
          getPrices: sl<GetInstantPrices>(),
          acknowledgePrices: sl<AcknowledgeInstantPrices>(),
        ),
      )
      // «البيع الفوري» on the home screen — INSTANT-PRICES-HANDOVER.md. The last prices are saved
      // per employee, for when the server cannot be reached.
      ..registerLazySingleton<InstantPriceRepository>(
        () => InstantPriceRepositoryImpl(
          sl<Dio>(),
          InstantPriceStore(sl<SharedPreferences>()),
          () => sl<Session>().user?.id,
        ),
      )
      ..registerLazySingleton<GetInstantPrices>(() => GetInstantPrices(sl<InstantPriceRepository>()))
      ..registerLazySingleton<AcknowledgeInstantPrices>(
        () => AcknowledgeInstantPrices(sl<InstantPriceRepository>()),
      )
      ..registerLazySingleton<GetInstantPriceReaders>(
        () => GetInstantPriceReaders(sl<InstantPriceRepository>()),
      )
      // «الاطلاع على الأسعار» on the product page, one per product shown.
      ..registerFactoryParam<InstantPriceReadersCubit, int, void>(
        (productId, _) => InstantPriceReadersCubit(
          getReaders: sl<GetInstantPriceReaders>(),
          productId: productId,
        ),
      )
      ..registerFactory<InstantPricesCubit>(
        () => InstantPricesCubit(
          getPrices: sl<GetInstantPrices>(),
          acknowledge: sl<AcknowledgeInstantPrices>(),
          pushes: sl<PushArrivals>().stream,
        ),
      )
      // «إعدادات الفروع».
      ..registerLazySingleton<BranchRepository>(() => BranchRepositoryImpl(sl<Dio>()))
      ..registerFactory<BranchesCubit>(() => BranchesCubit(sl<BranchRepository>()))
      // «متابعة العملاء» — CUSTOMER-FOLLOWUP-PLAN.md. The log is parameterised by the customer.
      ..registerLazySingleton<FollowupRepository>(() => FollowupRepositoryImpl(sl<Dio>()))
      // Parameterised by whose list: null for my own, an id for a colleague's (managers).
      ..registerFactoryParam<FollowupTodayCubit, int?, void>(
        (assigneeId, _) => FollowupTodayCubit(
          repository: sl<FollowupRepository>(),
          assigneeId: assigneeId,
        ),
      )
      ..registerFactory<FollowupBoardCubit>(
        () => FollowupBoardCubit(repository: sl<FollowupRepository>()),
      )
      ..registerFactoryParam<FollowupAttemptsCubit, FollowupAttemptsFilter, void>(
        (filter, _) => FollowupAttemptsCubit(repository: sl<FollowupRepository>(), filter: filter),
      )
      ..registerFactory<FollowupWorkersCubit>(
        () => FollowupWorkersCubit(repository: sl<FollowupRepository>()),
      )
      ..registerFactoryParam<FollowupLogCubit, int, void>(
        (customerId, _) =>
            FollowupLogCubit(repository: sl<FollowupRepository>(), customerId: customerId),
      )
      ..registerFactory<FollowupSettingsCubit>(
        () => FollowupSettingsCubit(repository: sl<FollowupRepository>()),
      )
      ..registerFactory<FollowupReassignCubit>(
        () => FollowupReassignCubit(repository: sl<FollowupRepository>()),
      );
  }

  /// التقارير — the figures the business is read by, rather than the records it is made of.
  ///
  /// Registered after the orders block because that is what it reads across; nothing here holds
  /// a reference to it, so the ordering is documentation rather than a dependency.
  ///
  /// No list Cubit and no `PagedCubit`: the report is one object about one period, so there is
  /// no page to ask for.
  /// الأدوات — لا مستودع ولا Dio.
  ///
  /// **وهذا هو كل ما يميّزها في هذا الملف:** لا شيء خلف هذه الحالات ينادي الشبكة، فلا عقد مجرّد
  /// ولا `*Impl`. حالتا الاستعمال حسابٌ ورسمٌ على الجهاز، مسجّلتان `LazySingleton` لأنهما بلا
  /// حالة — بينما الـ Cubit `Factory` كعادة كل Cubit شاشة: الرمز المعروض يخصّ فتحةً واحدة
  /// للشاشة، و`close()` في أولها كان سيترك ما بعدها يبعث في تيار ميت.
  static void _registerTools() {
    sl
      ..registerLazySingleton<GenerateQrCode>(GenerateQrCode.new)
      ..registerLazySingleton<SaveQrCodeImage>(SaveQrCodeImage.new)
      ..registerFactory<QrToolCubit>(
        () => QrToolCubit(generate: sl<GenerateQrCode>()),
      )
      ..registerLazySingleton<LoadDesignImage>(LoadDesignImage.new)
      ..registerLazySingleton<PreviewMockupRepository>(
        () => PreviewMockupRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetPreviewMockups>(
        () => GetPreviewMockups(sl<PreviewMockupRepository>()),
      )
      // Factory: the page owns its list and closes it on dispose.
      ..registerFactory<PreviewMockupsCubit>(
        () => PreviewMockupsCubit(sl<GetPreviewMockups>()),
      )
      ..registerLazySingleton<GetAllPreviewMockups>(
        () => GetAllPreviewMockups(sl<PreviewMockupRepository>()),
      )
      ..registerLazySingleton<CreatePreviewMockup>(
        () => CreatePreviewMockup(sl<PreviewMockupRepository>()),
      )
      ..registerLazySingleton<UpdatePreviewMockup>(
        () => UpdatePreviewMockup(sl<PreviewMockupRepository>()),
      )
      ..registerLazySingleton<ReplacePreviewMockupImage>(
        () => ReplacePreviewMockupImage(sl<PreviewMockupRepository>()),
      )
      ..registerLazySingleton<DeletePreviewMockup>(
        () => DeletePreviewMockup(sl<PreviewMockupRepository>()),
      )
      ..registerLazySingleton<ReorderPreviewMockups>(
        () => ReorderPreviewMockups(sl<PreviewMockupRepository>()),
      )
      // Factories: the manage list and the form each own their state and close with the screen.
      ..registerFactory<ManagePreviewMockupsCubit>(
        () => ManagePreviewMockupsCubit(
          getAll: sl<GetAllPreviewMockups>(),
          update: sl<UpdatePreviewMockup>(),
          reorder: sl<ReorderPreviewMockups>(),
          delete: sl<DeletePreviewMockup>(),
        ),
      )
      ..registerFactory<SavePreviewMockupCubit>(
        () => SavePreviewMockupCubit(
          create: sl<CreatePreviewMockup>(),
          update: sl<UpdatePreviewMockup>(),
          replaceImage: sl<ReplacePreviewMockupImage>(),
          delete: sl<DeletePreviewMockup>(),
        ),
      )
      // Lazy singleton and not a factory, because it is the cache of decoded product photos.
      // Its Dio is a bare one — no interceptors, no base URL: the photo URL is absolute and may
      // be on S3, which rejects the app's `Authorization` header.
      ..registerLazySingleton<LoadMockupImage>(
        () => LoadMockupImage(
          Dio(
            BaseOptions(
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
            ),
          ),
        ),
      )
      ..registerLazySingleton<SaveBagPreviewImage>(SaveBagPreviewImage.new)
      // Factory, and here it buys something extra: this Cubit owns a decoded `ui.Image` and
      // disposes it on close. A singleton would hold one customer's artwork in memory for the
      // life of the app, and hand the next screen an image it had already released.
      ..registerFactoryParam<BagPreviewCubit, PreviewMockup, void>(
        (initial, _) => BagPreviewCubit(
          loadImage: sl<LoadDesignImage>(),
          loadMockup: sl<LoadMockupImage>(),
          initial: initial,
        ),
      )
      // Factory: one calculator per visit. It holds a customer's list and nothing else, and
      // the next customer starts from an empty one.
      ..registerFactory<PriceCalculatorCubit>(
        () => PriceCalculatorCubit(getPriceQuote: sl<GetPriceQuote>()),
      );
  }

  static void _registerReports() {
    sl
      ..registerLazySingleton<ReportRepository>(
        () => ReportRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetProfitAndLoss>(
        () => GetProfitAndLoss(sl<ReportRepository>()),
      )
      // Factory: the screen owns its Cubit — the chosen period lives on it — and closes it on
      // dispose.
      ..registerFactory<ProfitAndLossCubit>(
        () => ProfitAndLossCubit(getSummary: sl<GetProfitAndLoss>()),
      )
      // Its Cubit takes the report's period, so the screen builds it with this use case.
      ..registerLazySingleton<GetDiscountedOrders>(
        () => GetDiscountedOrders(sl<ReportRepository>()),
      )
      ..registerLazySingleton<GetSalesStatistics>(
        () => GetSalesStatistics(sl<ReportRepository>()),
      )
      // Factory for the same reason as the one above, plus one of its own: the chosen preset
      // lives on this Cubit too, and a singleton would carry one reader's «اليوم» into the next
      // opening of the screen.
      ..registerFactory<SalesStatisticsCubit>(
        () => SalesStatisticsCubit(getStatistics: sl<GetSalesStatistics>()),
      );
  }

  /// Cities and their regions — the delivery map. Registered as one block per feature so a new
  /// feature is one method here, not six edits scattered through a 200-line function.
  /// Who carries our parcels.
  ///
  /// Two Cubits from one list: the management screen shows every company, and the dispatch
  /// picker shows only the ones a parcel may still be handed to — so `onlyActive` is a
  /// construction argument rather than a filter the screen has to remember to apply.
  /// الموردون وشحنات التوريد.
  ///
  /// The repository alone for now — the use cases and cubits arrive with the screens that need
  /// them, and registering a `GetVendors` nothing calls would be a factory for dead code. What
  /// this does buy is that the day a screen is written, it reaches the API through the same
  /// front door every other feature does rather than building its own `Dio` call.
  static void _registerVendors() {
    sl
      ..registerLazySingleton<VendorRepository>(
        () => VendorRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetVendors>(
        () => GetVendors(sl<VendorRepository>()),
      )
      ..registerLazySingleton<SaveVendor>(
        () => SaveVendor(sl<VendorRepository>()),
      )
      ..registerLazySingleton<SetVendorActive>(
        () => SetVendorActive(sl<VendorRepository>()),
      )
      // Screen-scoped: the list owns its Cubit and closes it on dispose.
      ..registerFactory<VendorsCubit>(
        () => VendorsCubit(getVendors: sl<GetVendors>()),
      )
      // The picker's own instance, narrowed to the suppliers an order may still be raised
      // against. A named registration rather than a parameter, because a picker asking the
      // same question as the management screen is what it must never do.
      ..registerFactory<VendorsCubit>(
        () => VendorsCubit(getVendors: sl<GetVendors>(), onlyActive: true),
        instanceName: activeVendorsCubit,
      )
      // Parameterised twice: the id it is about, and the row the list already had — which is
      // what lets the screen open filled instead of on a spinner.
      ..registerFactoryParam<VendorDetailCubit, int, Vendor?>(
        (vendorId, initial) => VendorDetailCubit(
          vendorId: vendorId,
          repository: sl<VendorRepository>(),
          setActive: sl<SetVendorActive>(),
          initial: initial,
        ),
      )
      // The numbers on a supplier's screen. Its own Cubit, so a summary that failed leaves the
      // contact details standing — see VendorPurchaseOrderCountsCubit.
      ..registerFactoryParam<VendorPurchaseOrderCountsCubit, int, void>(
        (vendorId, _) => VendorPurchaseOrderCountsCubit(
          vendorId: vendorId,
          getCounts: sl<GetPurchaseOrderCounts>(),
        ),
      )
      ..registerFactory<SaveVendorCubit>(
        () => SaveVendorCubit(
          saveVendor: sl<SaveVendor>(),
          setActive: sl<SetVendorActive>(),
        ),
      );
  }

  /// The picker's [VendorsCubit], as opposed to the management screen's.
  static const String activeVendorsCubit = 'vendors:active';

  /// النواقص — the repository and its use cases as lazy singletons, the three Cubits as
  /// factories: two of them carry a question or an id, and a screen opened twice must not share
  /// the first one's state.
  /// تذاكر التصميم.
  ///
  /// The detail cubit is a **factory taking the ticket id**, not a lazy singleton: it is a screen
  /// cubit, and `close()` on the first ticket somebody opened would leave every ticket after it
  /// emitting into a dead stream — the classic mistake RULES §4 names.
  static void _registerDesignTickets() {
    sl
      ..registerLazySingleton<DesignTicketRepository>(
        () => DesignTicketRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetDesignTickets>(
        () => GetDesignTickets(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<GetDesignTicketCounts>(
        () => GetDesignTicketCounts(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<GetDesignTicket>(
        () => GetDesignTicket(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<CreateDesignTicket>(
        () => CreateDesignTicket(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<UpdateDesignTicket>(
        () => UpdateDesignTicket(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<AssignDesignTicket>(
        () => AssignDesignTicket(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<AcceptDesignTicket>(
        () => AcceptDesignTicket(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<CancelDesignTicket>(
        () => CancelDesignTicket(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<AttachDesignTicketFile>(
        () => AttachDesignTicketFile(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<RemoveDesignTicketAttachment>(
        () => RemoveDesignTicketAttachment(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<SubmitDesignVersion>(
        () => SubmitDesignVersion(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<ReviewDesignVersion>(
        () => ReviewDesignVersion(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<WithdrawDesignVersion>(
        () => WithdrawDesignVersion(sl<DesignTicketRepository>()),
      )
      ..registerLazySingleton<SetDesignTicketPay>(
        () => SetDesignTicketPay(sl<DesignTicketRepository>()),
      )
      ..registerFactory<DesignTicketsCubit>(
        () => DesignTicketsCubit(
          getTickets: sl<GetDesignTickets>(),
          getCounts: sl<GetDesignTicketCounts>(),
          acceptTicket: sl<AcceptDesignTicket>(),
        ),
      )
      ..registerFactoryParam<DesignTicketDetailCubit, int, void>(
        (ticketId, _) => DesignTicketDetailCubit(
          ticketId: ticketId,
          getTicket: sl<GetDesignTicket>(),
          acceptTicket: sl<AcceptDesignTicket>(),
          assignTicket: sl<AssignDesignTicket>(),
          updateTicket: sl<UpdateDesignTicket>(),
          cancelTicket: sl<CancelDesignTicket>(),
          attachFile: sl<AttachDesignTicketFile>(),
          removeAttachment: sl<RemoveDesignTicketAttachment>(),
          submitVersion: sl<SubmitDesignVersion>(),
          reviewVersion: sl<ReviewDesignVersion>(),
          withdrawVersion: sl<WithdrawDesignVersion>(),
          setPay: sl<SetDesignTicketPay>(),
        ),
      )
      // ── «الرد داخل التذكرة»: على محرّك التذاكر الداخلية — DESIGN-TICKET-CHAT ──────────
      ..registerLazySingleton<DesignTicketThreadRepository>(
        () => DesignTicketThreadRepositoryImpl(sl<Dio>(), sl<RealtimeClient>()),
      )
      ..registerLazySingleton<GetDesignTicketThread>(
        () => GetDesignTicketThread(sl<DesignTicketThreadRepository>()),
      )
      ..registerLazySingleton<SendDesignTicketMessage>(
        () => SendDesignTicketMessage(sl<DesignTicketThreadRepository>()),
      )
      ..registerLazySingleton<EditDesignTicketMessage>(
        () => EditDesignTicketMessage(sl<DesignTicketThreadRepository>()),
      )
      ..registerLazySingleton<RetractDesignTicketMessage>(
        () => RetractDesignTicketMessage(sl<DesignTicketThreadRepository>()),
      )
      ..registerLazySingleton<MarkDesignTicketThreadRead>(
        () => MarkDesignTicketThreadRead(sl<DesignTicketThreadRepository>()),
      )
      ..registerLazySingleton<WatchDesignTicketThread>(
        () => WatchDesignTicketThread(sl<DesignTicketThreadRepository>()),
      )
      // A factory taking the ticket id, for the reason the detail cubit is one. The bell's new
      // count is handed to the shared badge, as the notes screen used to do.
      ..registerFactoryParam<DesignTicketThreadCubit, int, void>(
        (ticketId, _) => DesignTicketThreadCubit(
          ticketId: ticketId,
          me: sl<Session>().user?.id,
          get: sl<GetDesignTicketThread>(),
          send: sl<SendDesignTicketMessage>(),
          edit: sl<EditDesignTicketMessage>(),
          retract: sl<RetractDesignTicketMessage>(),
          markRead: sl<MarkDesignTicketThreadRead>(),
          watch: sl<WatchDesignTicketThread>(),
          voiceCache: sl<VoiceNoteCache>(),
          onBellCount: sl<UnreadBadgeCubit>().setCount,
        ),
      );
  }

  /// تذاكر الدعم — the desk.
  ///
  /// **A `registerFactoryParam` for the thread**, for the reason the order screen's is: a
  /// `TicketThreadCubit` is built *for* one ticket and needs that id at construction. A
  /// nullable field set afterwards is a Cubit that can exist not knowing what it is showing.
  static void _registerSupport() {
    sl
      ..registerLazySingleton<SupportRepository>(
        () => SupportRepositoryImpl(sl<Dio>(), sl<RealtimeClient>()),
      )
      ..registerLazySingleton<BrowseTickets>(() => BrowseTickets(sl<SupportRepository>()))
      ..registerLazySingleton<GetTicket>(() => GetTicket(sl<SupportRepository>()))
      ..registerLazySingleton<ReplyToTicket>(() => ReplyToTicket(sl<SupportRepository>()))
      ..registerLazySingleton<AssignTicket>(() => AssignTicket(sl<SupportRepository>()))
      ..registerLazySingleton<CloseTicket>(() => CloseTicket(sl<SupportRepository>()))
      ..registerLazySingleton<ReopenTicket>(() => ReopenTicket(sl<SupportRepository>()))
      ..registerLazySingleton<WatchTicketChanges>(
        () => WatchTicketChanges(sl<SupportRepository>()),
      )
      ..registerFactory<SupportTicketsCubit>(
        () => SupportTicketsCubit(browse: sl<BrowseTickets>(), watch: sl<WatchTicketChanges>()),
      )
      ..registerFactoryParam<TicketThreadCubit, int, void>(
        (ticketId, _) => TicketThreadCubit(
          ticketId: ticketId,
          get: sl<GetTicket>(),
          reply: sl<ReplyToTicket>(),
          assign: sl<AssignTicket>(),
          close: sl<CloseTicket>(),
          reopen: sl<ReopenTicket>(),
          watch: sl<WatchTicketChanges>(),
        ),
      );
  }

  /// التذاكر الداخلية بين الموظفين، ومعها الصوت.
  ///
  /// **المشغّلُ واحدٌ للتطبيق كلّه** (`registerLazySingleton`): رسالةٌ واحدة تُسمع في وقتٍ واحد،
  /// ومحادثتان تفتحان مشغّلين كانتا ستتكلّمان معاً. ويُبنى عند أوّل طلبٍ لا عند الإقلاع.
  ///
  /// **و«مَن أنا» يُقرأ ساعةَ يُبنى الـCubit** لا عند التسجيل: الجلسةُ تتبدّل بتسجيل الدخول والخروج.
  static void _registerInternalTickets() {
    sl
      ..registerLazySingleton<VoiceNoteCache>(VoiceNoteCache.new)
      ..registerLazySingleton<VoicePlayback>(() => VoicePlayback(cache: sl<VoiceNoteCache>()))
      ..registerLazySingleton<InternalTicketsRepository>(
        () => InternalTicketsRepositoryImpl(sl<Dio>(), sl<RealtimeClient>()),
      )
      ..registerLazySingleton<BrowseInternalTickets>(
        () => BrowseInternalTickets(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<GetInternalTicketsHome>(
        () => GetInternalTicketsHome(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<GetColleagues>(() => GetColleagues(sl<InternalTicketsRepository>()))
      ..registerLazySingleton<GetInternalCategories>(
        () => GetInternalCategories(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<OpenInternalTicket>(
        () => OpenInternalTicket(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<GetInternalTicket>(
        () => GetInternalTicket(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<SendInternalMessage>(
        () => SendInternalMessage(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<EditInternalMessage>(
        () => EditInternalMessage(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<RetractInternalMessage>(
        () => RetractInternalMessage(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<MarkInternalTicketRead>(
        () => MarkInternalTicketRead(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<MarkInternalTicketSeen>(
        () => MarkInternalTicketSeen(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<CloseInternalTicket>(
        () => CloseInternalTicket(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<TransferInternalTicket>(
        () => TransferInternalTicket(sl<InternalTicketsRepository>()),
      )
      ..registerLazySingleton<WatchInternalTickets>(
        () => WatchInternalTickets(sl<InternalTicketsRepository>()),
      )
      ..registerFactoryParam<InternalTicketsCubit, InternalTicketQuery, void>(
        (query, _) => InternalTicketsCubit(
          browse: sl<BrowseInternalTickets>(),
          watch: sl<WatchInternalTickets>(),
          me: sl<Session>().user?.id,
          query: query,
        ),
      )
      ..registerFactory<InternalTicketsHomeCubit>(
        () => InternalTicketsHomeCubit(
          get: sl<GetInternalTicketsHome>(),
          send: sl<SendInternalMessage>(),
          markSeen: sl<MarkInternalTicketSeen>(),
          watch: sl<WatchInternalTickets>(),
          me: sl<Session>().user?.id,
        ),
      )
      ..registerFactory<NewInternalTicketCubit>(
        () => NewInternalTicketCubit(
          colleagues: sl<GetColleagues>(),
          categories: sl<GetInternalCategories>(),
          open: sl<OpenInternalTicket>(),
        ),
      )
      ..registerFactoryParam<InternalThreadCubit, int, void>(
        (ticketId, _) => InternalThreadCubit(
          ticketId: ticketId,
          me: sl<Session>().user?.id,
          get: sl<GetInternalTicket>(),
          send: sl<SendInternalMessage>(),
          edit: sl<EditInternalMessage>(),
          retract: sl<RetractInternalMessage>(),
          markRead: sl<MarkInternalTicketRead>(),
          close: sl<CloseInternalTicket>(),
          transfer: sl<TransferInternalTicket>(),
          colleagues: sl<GetColleagues>(),
          watch: sl<WatchInternalTickets>(),
          voiceCache: sl<VoiceNoteCache>(),
        ),
      );
  }

  static void _registerShortages() {
    sl
      ..registerLazySingleton<ShortageRepository>(() => ShortageRepositoryImpl(sl<Dio>()))
      ..registerLazySingleton<GetShortages>(() => GetShortages(sl<ShortageRepository>()))
      ..registerLazySingleton<GetShortageCounts>(() => GetShortageCounts(sl<ShortageRepository>()))
      ..registerLazySingleton<GetShortage>(() => GetShortage(sl<ShortageRepository>()))
      ..registerLazySingleton<CreateShortage>(() => CreateShortage(sl<ShortageRepository>()))
      ..registerLazySingleton<UpdateShortage>(() => UpdateShortage(sl<ShortageRepository>()))
      ..registerLazySingleton<ChangeShortageStatus>(
        () => ChangeShortageStatus(sl<ShortageRepository>()),
      )
      ..registerLazySingleton<AssignShortage>(() => AssignShortage(sl<ShortageRepository>()))
      ..registerLazySingleton<RecordShortageSupply>(
        () => RecordShortageSupply(sl<ShortageRepository>()),
      )
      ..registerLazySingleton<ReverseShortageSupply>(
        () => ReverseShortageSupply(sl<ShortageRepository>()),
      )
      ..registerLazySingleton<SetShortageWarehouseQuantity>(
        () => SetShortageWarehouseQuantity(sl<ShortageRepository>()),
      )
      ..registerFactory<ShortagesCubit>(
        () => ShortagesCubit(
          getShortages: sl<GetShortages>(),
          getCounts: sl<GetShortageCounts>(),
        ),
      )
      ..registerFactoryParam<ShortageDetailCubit, int, void>(
        (shortageId, _) => ShortageDetailCubit(
          shortageId: shortageId,
          getShortage: sl<GetShortage>(),
          changeStatus: sl<ChangeShortageStatus>(),
          assignShortage: sl<AssignShortage>(),
          recordSupply: sl<RecordShortageSupply>(),
          reverseSupply: sl<ReverseShortageSupply>(),
          setWarehouseQuantity: sl<SetShortageWarehouseQuantity>(),
        ),
      )
      ..registerFactory<SaveShortageCubit>(
        () => SaveShortageCubit(
          createShortage: sl<CreateShortage>(),
          updateShortage: sl<UpdateShortage>(),
        ),
      );
  }

  static void _registerPurchaseOrders() {
    sl
      ..registerLazySingleton<PurchaseOrderRepository>(
        () => PurchaseOrderRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetPurchaseOrders>(
        () => GetPurchaseOrders(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<GetPurchaseOrder>(
        () => GetPurchaseOrder(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<GetPurchaseOrderCounts>(
        () => GetPurchaseOrderCounts(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<SavePurchaseOrder>(
        () => SavePurchaseOrder(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<ChangePurchaseOrderStatus>(
        () => ChangePurchaseOrderStatus(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<ReceivePurchaseOrderArrival>(
        () => ReceivePurchaseOrderArrival(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<ReverseReceipt>(
        () => ReverseReceipt(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<RefundCost>(
        () => RefundCost(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<ReverseCostRefund>(
        () => ReverseCostRefund(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<GetReturnables>(
        () => GetReturnables(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<ReturnToVendor>(
        () => ReturnToVendor(sl<PurchaseOrderRepository>()),
      )
      ..registerLazySingleton<ReverseReturn>(
        () => ReverseReturn(sl<PurchaseOrderRepository>()),
      )
      ..registerFactory<PurchaseOrdersCubit>(
        () => PurchaseOrdersCubit(getOrders: sl<GetPurchaseOrders>()),
      )
      // Parameterised on the id: this screen is *about* one order.
      ..registerFactoryParam<PurchaseOrderDetailCubit, int, void>(
        (purchaseOrderId, _) => PurchaseOrderDetailCubit(
          purchaseOrderId: purchaseOrderId,
          getOrder: sl<GetPurchaseOrder>(),
          changeStatus: sl<ChangePurchaseOrderStatus>(),
          receiveArrival: sl<ReceivePurchaseOrderArrival>(),
          reverseReceiptUseCase: sl<ReverseReceipt>(),
          refundCostUseCase: sl<RefundCost>(),
          reverseCostRefundUseCase: sl<ReverseCostRefund>(),
          reverseReturnUseCase: sl<ReverseReturn>(),
        ),
      )
      // One order's return, on a page of its own.
      ..registerFactoryParam<ReturnToVendorCubit, int, void>(
        (purchaseOrderId, _) => ReturnToVendorCubit(
          purchaseOrderId: purchaseOrderId,
          getReturnables: sl<GetReturnables>(),
          returnToVendor: sl<ReturnToVendor>(),
        ),
      )
      // **ويحمل بابَ الصندوق معه**: أمرٌ يُنشأ ليشتريه الصندوق يُموَّل في الضغطة نفسِها، فلا
      // تُترك الشاشةُ ليُبحث بعدها عن زرٍّ في تفصيل الأمر.
      ..registerFactory<SavePurchaseOrderCubit>(
        () => SavePurchaseOrderCubit(
          saveOrder: sl<SavePurchaseOrder>(),
          buyWithFund: sl<BuyWithFund>(),
        ),
      )
      // One fixed question, asked from a supplier's screen. Parameterised on the filter for the
      // same reason the orders one is: the question is settled before the screen opens.
      ..registerFactoryParam<
        FilteredPurchaseOrdersCubit,
        PurchaseOrdersFilter,
        void
      >(
        (filter, _) => FilteredPurchaseOrdersCubit(
          getOrders: sl<GetPurchaseOrders>(),
          filter: filter,
        ),
      );
  }

  /// معدلات تكلفة التصنيع — the standing costs an order is charged when it enters printing.
  ///
  /// Registered beside the purchase orders rather than inside orders, because it is the same
  /// kind of thing the delivery map and مجالات العمل are: reference data curated in one place
  /// and read by everything else.
  ///
  /// Both Cubits are factories: a screen-scoped Cubit registered as a singleton leaves every
  /// later screen emitting into a stream the first one closed.
  static void _registerManufacturingCostRates() {
    sl
      ..registerLazySingleton<ManufacturingCostRateRepository>(
        () => ManufacturingCostRateRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetManufacturingCostRates>(
        () => GetManufacturingCostRates(sl<ManufacturingCostRateRepository>()),
      )
      ..registerLazySingleton<GetManufacturingCostRate>(
        () => GetManufacturingCostRate(sl<ManufacturingCostRateRepository>()),
      )
      ..registerLazySingleton<SaveManufacturingCostRate>(
        () => SaveManufacturingCostRate(sl<ManufacturingCostRateRepository>()),
      )
      ..registerLazySingleton<SetManufacturingCostRateActivation>(
        () => SetManufacturingCostRateActivation(
          sl<ManufacturingCostRateRepository>(),
        ),
      )
      ..registerLazySingleton<DeleteManufacturingCostRate>(
        () =>
            DeleteManufacturingCostRate(sl<ManufacturingCostRateRepository>()),
      )
      ..registerFactory<ManufacturingCostRatesCubit>(
        () => ManufacturingCostRatesCubit(
          getRates: sl<GetManufacturingCostRates>(),
          setRateActivation: sl<SetManufacturingCostRateActivation>(),
          deleteRate: sl<DeleteManufacturingCostRate>(),
        ),
      )
      ..registerFactory<SaveManufacturingCostRateCubit>(
        () => SaveManufacturingCostRateCubit(
          saveRate: sl<SaveManufacturingCostRate>(),
        ),
      );
  }

  static void _registerShippingCompanies() {
    sl
      ..registerLazySingleton<ShippingCompanyRepository>(
        () => ShippingCompanyRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetShippingCompanies>(
        () => GetShippingCompanies(sl<ShippingCompanyRepository>()),
      )
      ..registerLazySingleton<SaveShippingCompany>(
        () => SaveShippingCompany(sl<ShippingCompanyRepository>()),
      )
      ..registerFactory<ShippingCompaniesCubit>(
        () => ShippingCompaniesCubit(getCompanies: sl<GetShippingCompanies>()),
      )
      // A second registration rather than a parameter, because the caller never chooses: the
      // picker wants the carriers a parcel may still be handed to, always.
      ..registerFactory<ShippingCompaniesCubit>(
        () => ShippingCompaniesCubit(
          getCompanies: sl<GetShippingCompanies>(),
          onlyActive: true,
        ),
        instanceName: 'active-only',
      )
      ..registerFactory<SaveShippingCompanyCubit>(
        () => SaveShippingCompanyCubit(saveCompany: sl<SaveShippingCompany>()),
      );
  }

  /// مجالات العمل — the trades a customer's shop can be in.
  ///
  /// Registered beside the delivery map rather than inside customers, because it is the same
  /// kind of thing: a short curated list that other screens pick from.
  static void _registerBusinessFields() {
    sl
      ..registerLazySingleton<BusinessFieldRepository>(
        () => BusinessFieldRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetBusinessFields>(
        () => GetBusinessFields(sl<BusinessFieldRepository>()),
      )
      ..registerLazySingleton<SaveBusinessField>(
        () => SaveBusinessField(sl<BusinessFieldRepository>()),
      )
      ..registerLazySingleton<SetBusinessFieldActivation>(
        () => SetBusinessFieldActivation(sl<BusinessFieldRepository>()),
      )
      ..registerLazySingleton<DeleteBusinessField>(
        () => DeleteBusinessField(sl<BusinessFieldRepository>()),
      )
      // Factory: the list screen owns its Cubit and closes it on dispose.
      ..registerFactory<BusinessFieldsCubit>(
        () => BusinessFieldsCubit(
          getBusinessFields: sl<GetBusinessFields>(),
          setActivation: sl<SetBusinessFieldActivation>(),
          deleteBusinessField: sl<DeleteBusinessField>(),
        ),
      )
      // The customer form's picker asks for the offered fields only — a stopped trade is one
      // nobody should be able to pick *today*, while the management screen must still see it.
      // A named registration rather than a parameter, so the sheet asks for what it means.
      ..registerFactory<BusinessFieldsCubit>(
        () => BusinessFieldsCubit(
          getBusinessFields: sl<GetBusinessFields>(),
          setActivation: sl<SetBusinessFieldActivation>(),
          deleteBusinessField: sl<DeleteBusinessField>(),
        )..isActive = true,
        instanceName: 'active-only',
      )
      ..registerFactory<SaveBusinessFieldCubit>(
        () =>
            SaveBusinessFieldCubit(saveBusinessField: sl<SaveBusinessField>()),
      );
  }

  /// تصنيفات المنتجات — the headings the catalogue is organised under.
  ///
  /// Registered beside مجالات العمل rather than inside products, because it is the same kind of
  /// thing: a short curated list that other screens pick from.
  static void _registerProductCategories() {
    sl
      ..registerLazySingleton<ProductCategoryRepository>(
        () => ProductCategoryRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetProductCategories>(
        () => GetProductCategories(sl<ProductCategoryRepository>()),
      )
      ..registerLazySingleton<SaveProductCategory>(
        () => SaveProductCategory(sl<ProductCategoryRepository>()),
      )
      ..registerLazySingleton<SetProductCategoryActivation>(
        () => SetProductCategoryActivation(sl<ProductCategoryRepository>()),
      )
      ..registerLazySingleton<DeleteProductCategory>(
        () => DeleteProductCategory(sl<ProductCategoryRepository>()),
      )
      ..registerLazySingleton<ReorderProductCategories>(
        () => ReorderProductCategories(sl<ProductCategoryRepository>()),
      )
      // Not owned by the list's Cubit: setting a picture is the *sheet's* operation, and the
      // sheet is the only thing that knows which file was picked.
      ..registerLazySingleton<SetProductCategoryImage>(
        () => SetProductCategoryImage(sl<ProductCategoryRepository>()),
      )
      // Factory: the list screen owns its Cubit and closes it on dispose.
      ..registerFactory<ProductCategoriesCubit>(
        () => ProductCategoriesCubit(
          getCategories: sl<GetProductCategories>(),
          setActivation: sl<SetProductCategoryActivation>(),
          deleteCategory: sl<DeleteProductCategory>(),
          reorderCategories: sl<ReorderProductCategories>(),
        ),
      )
      // The product form's picker and the catalogue's filter both ask for the offered ones
      // only — a stopped heading is one nobody should be able to file under *today*, while the
      // management screen must still see it. A named registration rather than a parameter, so
      // the caller asks for what it means.
      ..registerFactory<ProductCategoriesCubit>(
        () =>
            ProductCategoriesCubit(
                getCategories: sl<GetProductCategories>(),
                setActivation: sl<SetProductCategoryActivation>(),
                deleteCategory: sl<DeleteProductCategory>(),
                reorderCategories: sl<ReorderProductCategories>(),
              )
              ..isActive = true
              // A heading holding subheadings is a heading, not a slot: offering one here would be
              // offering a choice the server refuses with «اختر أحد فروعه».
              ..leafOnly = true,
        instanceName: activeProductCategoriesCubit,
      )
      ..registerFactory<SaveProductCategoryCubit>(
        () => SaveProductCategoryCubit(
          saveCategory: sl<SaveProductCategory>(),
          setImage: sl<SetProductCategoryImage>(),
        ),
      );
  }

  /// المخزن — the places, the shelves and the ledger.
  ///
  /// One repository for all three, because they are one context: a balance only ever changes
  /// through a movement, and a screen that showed one without the other would be showing half
  /// an answer.
  static void _registerWarehouses() {
    sl
      ..registerLazySingleton<WarehouseRepository>(
        () => WarehouseRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetWarehouses>(
        () => GetWarehouses(sl<WarehouseRepository>()),
      )
      ..registerLazySingleton<SaveWarehouse>(
        () => SaveWarehouse(sl<WarehouseRepository>()),
      )
      ..registerLazySingleton<DeleteWarehouse>(
        () => DeleteWarehouse(sl<WarehouseRepository>()),
      )
      ..registerLazySingleton<GetWarehouseStocks>(
        () => GetWarehouseStocks(sl<WarehouseRepository>()),
      )
      ..registerLazySingleton<GetStockSummary>(
        () => GetStockSummary(sl<WarehouseRepository>()),
      )
      ..registerLazySingleton<SetLowStockThreshold>(
        () => SetLowStockThreshold(sl<WarehouseRepository>()),
      )
      ..registerLazySingleton<GetStockMovements>(
        () => GetStockMovements(sl<WarehouseRepository>()),
      )
      ..registerLazySingleton<GetStockBatches>(
        () => GetStockBatches(sl<WarehouseRepository>()),
      )
      ..registerLazySingleton<RevalueStockBatch>(
        () => RevalueStockBatch(sl<WarehouseRepository>()),
      )
      ..registerLazySingleton<RecordStockMovement>(
        () => RecordStockMovement(sl<WarehouseRepository>()),
      )
      // Factories: each list screen owns its Cubit and closes it on dispose.
      ..registerFactory<WarehousesCubit>(
        () => WarehousesCubit(
          getWarehouses: sl<GetWarehouses>(),
          deleteWarehouse: sl<DeleteWarehouse>(),
        ),
      )
      // Parameterised: the shelves screen is *about* one warehouse, so the id is a construction
      // argument rather than something the Cubit is told afterwards.
      ..registerFactoryParam<WarehouseStocksCubit, int, void>(
        (warehouseId, _) => WarehouseStocksCubit(
          warehouseId: warehouseId,
          getStocks: sl<GetWarehouseStocks>(),
          setThreshold: sl<SetLowStockThreshold>(),
        ),
      )
      // Beside the list rather than inside it: the list narrows with the filter and the header
      // above it must not, so they are two Cubits over the same warehouse id.
      ..registerFactoryParam<StockSummaryCubit, int, void>(
        (warehouseId, _) => StockSummaryCubit(
          warehouseId: warehouseId,
          getSummary: sl<GetStockSummary>(),
        ),
      )
      // Two nullable params, because the ledger is read at three zoom levels: the whole
      // workshop, one place, or one size in one place — and the last is what a shelf's own
      // history is.
      ..registerFactoryParam<StockMovementsCubit, int?, int?>(
        (warehouseId, stockItemId) => StockMovementsCubit(
          getMovements: sl<GetStockMovements>(),
          warehouseId: warehouseId,
          stockItemId: stockItemId,
        ),
      )
      // The cost layers under one shelf. The record is (warehouse, shelf, remaining?): the
      // shelf's screen opens one over what is left and, behind a fold, one over what is spent.
      ..registerFactoryParam<StockBatchesCubit, ({int warehouseId, int stockItemId}), bool>(
        (shelf, remaining) => StockBatchesCubit(
          getBatches: sl<GetStockBatches>(),
          revalueBatch: sl<RevalueStockBatch>(),
          warehouseId: shelf.warehouseId,
          stockItemId: shelf.stockItemId,
          remaining: remaining,
        ),
      )
      ..registerFactory<SaveWarehouseCubit>(
        () => SaveWarehouseCubit(saveWarehouse: sl<SaveWarehouse>()),
      )
      ..registerFactory<RecordMovementCubit>(
        () => RecordMovementCubit(recordMovement: sl<RecordStockMovement>()),
      )
      // Beside the recording form rather than inside it: what is on the shelf is a question the
      // form asks while it is being filled in, and it must not take the form down when it
      // cannot be answered.
      ..registerFactory<ShelfBalanceCubit>(
        () => ShelfBalanceCubit(getStocks: sl<GetWarehouseStocks>()),
      );
  }

  /// أصناف المخزون — the shelves themselves: a material at a size, and the only thing a
  /// warehouse now holds a quantity of.
  ///
  /// **Not part of `_registerWarehouses`, and the boundary is real.** A shelf exists whether or
  /// not any warehouse holds it, it is named from three other features — the recording sheet,
  /// the purchase-order line and the product form all open `showStockItemPicker` — and its unit
  /// is changed from its own screen. Folding it into the warehouses block would make the
  /// warehouses module look like the owner of something every one of those reaches past it for.
  ///
  /// **`StockItemsCubit` is a factory and every one of those callers is why.** A picker opens
  /// pre-filtered to the variant's size (`loadForSize`) while the list screen behind it is
  /// showing something else entirely; one shared instance would narrow the list under the sheet
  /// and blank it when the sheet closed its Cubit.
  ///
  /// No `registerFactoryParam` here, unlike the group's sizes sheet: the picker's size is a
  /// *filter* it applies after construction, not the identity of what the Cubit is about — a
  /// 25*35 bag can legitimately be cut from a wider sheet, and «كل المقاسات» is one tap away.
  static void _registerStockItems() {
    sl
      ..registerLazySingleton<StockItemRepository>(
        () => StockItemRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetStockItems>(
        () => GetStockItems(sl<StockItemRepository>()),
      )
      ..registerLazySingleton<GetStockItem>(
        () => GetStockItem(sl<StockItemRepository>()),
      )
      ..registerLazySingleton<SaveStockItem>(
        () => SaveStockItem(sl<StockItemRepository>()),
      )
      // Its own use case rather than a flag on [SaveStockItem], because it is not a save: the
      // server empties every warehouse holding the shelf through a recorded «تسوية نقص» before
      // the unit moves. 200 bags are not 200 kilograms, so what was there leaves through the
      // ledger rather than being relabelled — which is why the screen asks first.
      ..registerLazySingleton<SetStockItemUnit>(
        () => SetStockItemUnit(sl<StockItemRepository>()),
      )
      // Its own use case for the same reason: it is not part of saving the row. It rewires other
      // rows — `stock_item_id` on product sizes — through the one endpoint that can do it without
      // resending the products those sizes belong to.
      ..registerLazySingleton<SetStockItemVariants>(
        () => SetStockItemVariants(sl<StockItemRepository>()),
      )
      ..registerLazySingleton<DeleteStockItem>(
        () => DeleteStockItem(sl<StockItemRepository>()),
      )
      ..registerFactory<StockItemsCubit>(
        () => StockItemsCubit(
          getStockItems: sl<GetStockItems>(),
          deleteStockItem: sl<DeleteStockItem>(),
        ),
      )
      ..registerFactory<SaveStockItemCubit>(
        () => SaveStockItemCubit(
          saveStockItem: sl<SaveStockItem>(),
          setStockItemUnit: sl<SetStockItemUnit>(),
          setStockItemVariants: sl<SetStockItemVariants>(),
        ),
      )
      // Takes the id it is about, and null while creating — a new material has no links to read
      // and no id to read them by. `GET /stock-items/{id}` is the only response carrying the
      // sizes; the listing carries their count and not the rows, which is why the form has to ask
      // before anything may be ticked. See [StockItemLinksCubit].
      ..registerFactoryParam<StockItemLinksCubit, int?, void>(
        (stockItemId, _) => StockItemLinksCubit(
          getStockItem: sl<GetStockItem>(),
          stockItemId: stockItemId,
        ),
      );
  }

  /// مجموعات الأصناف — the material a shelf is a *size of*.
  ///
  /// **Its own block rather than a few more lines inside `_registerWarehouses`**, even though a
  /// material is only ever met through the stock: a group holds no quantity and belongs to no
  /// warehouse, and filing it under the warehouses would say it does. It is the catalogue side
  /// of the inventory — «كيس شحن» once, so nobody points each product size at its pile by hand.
  ///
  /// Registered **after** the shelves it names, because that is the direction the dependency
  /// runs: this module reads `StockUnit` and `StockItem` from `features/stock_items` and that
  /// module reads nothing back. GetIt does not care about the order — the reader does.
  static void _registerStockItemGroups() {
    sl
      ..registerLazySingleton<StockItemGroupRepository>(
        () => StockItemGroupRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetStockItemGroups>(
        () => GetStockItemGroups(sl<StockItemGroupRepository>()),
      )
      ..registerLazySingleton<GetStockItemGroup>(
        () => GetStockItemGroup(sl<StockItemGroupRepository>()),
      )
      ..registerLazySingleton<SaveStockItemGroup>(
        () => SaveStockItemGroup(sl<StockItemGroupRepository>()),
      )
      ..registerLazySingleton<DeleteStockItemGroup>(
        () => DeleteStockItemGroup(sl<StockItemGroupRepository>()),
      )
      // Factory, and not negotiable here: the same Cubit backs both the list screen and the
      // material picker the product form opens, and the picker asks for the active materials
      // only. Shared, one sheet's `loadActiveOnly()` would quietly hide every stopped material
      // from the list screen underneath it — and closing the sheet would close the list's Cubit.
      ..registerFactory<StockItemGroupsCubit>(
        () => StockItemGroupsCubit(
          getGroups: sl<GetStockItemGroups>(),
          deleteGroup: sl<DeleteStockItemGroup>(),
        ),
      )
      ..registerFactory<SaveStockItemGroupCubit>(
        () => SaveStockItemGroupCubit(saveGroup: sl<SaveStockItemGroup>()),
      )
      // Parameterised for the reason the warehouse's shelves are: the sheet is *about* one
      // material, so which one is a construction argument rather than something the Cubit is
      // told afterwards and might be asked for twice with two different answers. The sizes of a
      // material arrive only on `GET /stock-item-groups/{id}` — the list endpoint carries a
      // count and no rows — so this is a fetch of its own, not a slice of the list above it.
      ..registerFactoryParam<StockItemGroupItemsCubit, int, void>(
        (groupId, _) => StockItemGroupItemsCubit(
          groupId: groupId,
          getGroup: sl<GetStockItemGroup>(),
        ),
      );
  }

  static void _registerCities() {
    sl
      ..registerLazySingleton<CityRepository>(
        () => CityRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetCities>(() => GetCities(sl<CityRepository>()))
      ..registerLazySingleton<GetCityRegions>(
        () => GetCityRegions(sl<CityRepository>()),
      )
      // Factory: the list screen owns its Cubit and closes it on dispose.
      ..registerFactory<CitiesCubit>(
        () => CitiesCubit(getCities: sl<GetCities>()),
      )
      // Parameterised, like the customer's and the order's: the regions screen is *about* one
      // city, so the id is a construction argument rather than something the Cubit is told
      // afterwards.
      ..registerFactoryParam<CityRegionsCubit, int, void>(
        (cityId, _) => CityRegionsCubit(
          cityId: cityId,
          getCityRegions: sl<GetCityRegions>(),
        ),
      );
  }

  /// Customers, and the shops they sell from. Only creating one is wired so far — the list and
  /// the edit screen land on this same block.
  static void _registerCustomers() {
    sl
      ..registerLazySingleton<CustomerRepository>(
        () => CustomerRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetCustomers>(
        () => GetCustomers(sl<CustomerRepository>()),
      )
      // Factory: the list screen owns its Cubit and closes it on dispose.
      ..registerFactory<CustomersCubit>(
        () => CustomersCubit(getCustomers: sl<GetCustomers>()),
      )
      // The same Cubit asking the narrower question, for the picker behind «طلبية جديدة» — the
      // العملاء tab is the record and shows everyone, an order is only ever taken for a customer
      // the shop still sells to. Named rather than a second class, exactly like the vendors pair.
      ..registerFactory<CustomersCubit>(
        () =>
            CustomersCubit(getCustomers: sl<GetCustomers>(), onlyActive: true),
        instanceName: activeCustomersCubit,
      )
      ..registerLazySingleton<CreateCustomer>(
        () => CreateCustomer(sl<CustomerRepository>()),
      )
      ..registerLazySingleton<UpdateCustomer>(
        () => UpdateCustomer(sl<CustomerRepository>()),
      )
      ..registerLazySingleton<GetCustomer>(
        () => GetCustomer(sl<CustomerRepository>()),
      )
      ..registerLazySingleton<SetCustomerActivation>(
        () => SetCustomerActivation(sl<CustomerRepository>()),
      )
      // Parameterised: the detail screen is *about* one customer, so the id is a construction
      // argument rather than something the Cubit is told after the fact and might be asked for
      // twice with two different answers.
      ..registerFactoryParam<CustomerDetailCubit, int, void>(
        (customerId, _) => CustomerDetailCubit(
          customerId: customerId,
          getCustomer: sl<GetCustomer>(),
          setActivation: sl<SetCustomerActivation>(),
        ),
      )
      // The three numbers over «إدارة الطلبات» on the same screen. Its own Cubit rather than
      // three more fields on the one above, because losing the numbers must not blank a page of
      // contact details that arrived fine — see CUSTOMER-ORDERS-SECTION.md §٣.
      //
      // It reaches into the orders feature for `GetOrderCounts`, which is the whole reason that
      // use case takes a `customerId` it was born with: the summary endpoint has always been
      // able to answer about one person.
      ..registerFactoryParam<CustomerOrderCountsCubit, int, void>(
        (customerId, _) => CustomerOrderCountsCubit(
          customerId: customerId,
          getCounts: sl<GetOrderCounts>(),
        ),
      )
      // Factory: the form owns its Cubit and closes it on dispose. A singleton here would hand
      // the second customer the closed Cubit of the first.
      ..registerFactory<AddCustomerCubit>(
        () => AddCustomerCubit(
          createCustomer: sl<CreateCustomer>(),
          updateCustomer: sl<UpdateCustomer>(),
        ),
      )
      // ── the customer's artwork ───────────────────────────────────────────────
      // Its own repository rather than four more methods on `CustomerRepository`: everything
      // here is scoped to one customer, one call is multipart with a progress stream, and
      // nothing here paginates.
      ..registerLazySingleton<CustomerDesignRepository>(
        () => CustomerDesignRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetCustomerDesigns>(
        () => GetCustomerDesigns(sl<CustomerDesignRepository>()),
      )
      ..registerLazySingleton<UploadCustomerDesign>(
        () => UploadCustomerDesign(sl<CustomerDesignRepository>()),
      )
      ..registerLazySingleton<SetCustomerDesignColors>(
        () => SetCustomerDesignColors(sl<CustomerDesignRepository>()),
      )
      ..registerLazySingleton<RenameCustomerDesign>(
        () => RenameCustomerDesign(sl<CustomerDesignRepository>()),
      )
      // لا Cubit له: الحفظ فعلٌ واحد لا حالة تُمسك — الإشعار بعده هو كل ما يُرى — فيناديه
      // العارض مباشرةً.
      ..registerLazySingleton<SaveDesignToDevice>(
        () => SaveDesignToDevice(sl<CustomerDesignRepository>(), sl<DeviceSaver>()),
      )
      ..registerLazySingleton<DeleteCustomerDesign>(
        () => DeleteCustomerDesign(sl<CustomerDesignRepository>()),
      )
      // Parameterised on the customer, like the detail screen's: a library is *of* somebody.
      ..registerFactoryParam<CustomerDesignsCubit, int, void>(
        (customerId, _) => CustomerDesignsCubit(
          customerId: customerId,
          getDesigns: sl<GetCustomerDesigns>(),
          uploadDesign: sl<UploadCustomerDesign>(),
          renameDesign: sl<RenameCustomerDesign>(),
          setDesignColors: sl<SetCustomerDesignColors>(),
          deleteDesign: sl<DeleteCustomerDesign>(),
        ),
      )
      // ── what staff say to each other about the customer ──────────────────────
      // Its own repository for the same reason the design library has one: everything here is
      // scoped to a single customer and none of it paginates.
      ..registerLazySingleton<CommentRepository>(
        () => CommentRepositoryImpl(sl<Dio>()),
      )
      ..registerLazySingleton<GetComments>(() => GetComments(sl<CommentRepository>()))
      ..registerLazySingleton<AddComment>(() => AddComment(sl<CommentRepository>()))
      ..registerLazySingleton<EditComment>(() => EditComment(sl<CommentRepository>()))
      ..registerLazySingleton<DeleteComment>(() => DeleteComment(sl<CommentRepository>()))
      // Parameterised on the subject rather than an id: the notes screen is about one record,
      // and *which kind* of record is half of what identifies it.
      ..registerFactoryParam<CommentsCubit, CommentSubject, void>(
        (subject, _) => CommentsCubit(
          subject: subject,
          getComments: sl<GetComments>(),
          addComment: sl<AddComment>(),
          editComment: sl<EditComment>(),
          deleteComment: sl<DeleteComment>(),
        ),
      );
  }

  /// The categories a product may actually be filed under today — the stopped ones are absent.
  /// Asked for by the product form's picker and by the catalogue's filter row.
  static const String activeProductCategoriesCubit =
      'product-categories:active';

  /// The customers list narrowed to the ones still being sold to. See `showCustomerPicker`.
  static const String activeCustomersCubit = 'customers:active';

  /// This device's own preferences — no network, no account.
  static void _registerSettings() {
    sl
      ..registerLazySingleton<SettingsRepository>(
        () => SettingsRepositoryImpl(sl<SharedPreferences>()),
      )
      ..registerLazySingleton<GetSettings>(
        () => GetSettings(sl<SettingsRepository>()),
      )
      ..registerLazySingleton<SetNotificationsEnabled>(
        () => SetNotificationsEnabled(sl<SettingsRepository>()),
      )
      // Factory: the settings screen owns its Cubit and closes it on dispose.
      ..registerFactory<SettingsCubit>(
        () => SettingsCubit(
          getSettings: sl<GetSettings>(),
          setNotificationsEnabled: sl<SetNotificationsEnabled>(),
          push: sl<PushService>(),
        ),
      );
  }

  /// Tests only. Never called by the running app.
  @visibleForTesting
  static Future<void> reset() async {
    await sl.reset();
    _isInitialized = false;
  }
}
