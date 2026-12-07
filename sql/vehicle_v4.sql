/*==============================================================*/
/* DBMS name:      ORACLE Version 19c                           */
/* Created on:     2026/12/3 8:55:10                            */
/*==============================================================*/


drop index daum_wx_uid;

drop index daum_wx_p_oid;

drop index daum_wx_oid;

drop index daum_phno;

drop index daum_ucode;

drop index daum_uid;

alter table d_app_user_msg
   drop primary key cascade;

drop table d_app_user_msg cascade constraints;

drop index dam_orgx;

alter table d_area_msg
   drop primary key cascade;

drop table d_area_msg cascade constraints;

drop index damh_aidx;

drop index damh_orgx2;

alter table d_area_msg_his
   drop primary key cascade;

drop table d_area_msg_his cascade constraints;

drop index dap_areaid;

alter table d_area_point
   drop primary key cascade;

drop table d_area_point cascade constraints;

drop index dap_areaid2;

alter table d_area_point_his
   drop primary key cascade;

drop table d_area_point_his cascade constraints;

drop index ddl_user_id;

drop index ddl_emp_id;

drop index ddl_l_no;

alter table d_driver_lis
   drop primary key cascade;

drop table d_driver_lis cascade constraints;

drop index ddl_his_dl_id;

drop index ddl_his_user_id;

drop index ddl_his_emp_id;

drop index ddl_his_l_no;

drop table d_driver_lis_his cascade constraints;

alter table d_employee_msg
   drop primary key cascade;

drop table d_employee_msg cascade constraints;

drop index dic_user_id;

drop index dic_emp_id;

drop index dic_iccid;

alter table d_id_card
   drop primary key cascade;

drop table d_id_card cascade constraints;

drop index dic_user_id2;

drop index dic_emp_id2;

drop index dic_iccid2;

alter table d_id_card_his
   drop primary key cascade;

drop table d_id_card_his cascade constraints;

drop index dlu_phnox;

drop index dlu_ucdx;

alter table d_login_user
   drop primary key cascade;

drop table d_login_user cascade constraints;

drop index dluh_uidx;

drop index dluh_phnox;

drop index dluh_ucdx;

drop table d_login_user_his cascade constraints;

drop index org_area_speed_idx;

drop table d_org_area_ovspeed cascade constraints;

drop index org_area_speed_his_idx;

alter table d_org_area_ovspeed_his
   drop primary key cascade;

drop table d_org_area_ovspeed_his cascade constraints;

drop index org_idx;

drop index org_area_idx;

drop table d_org_area_switch cascade constraints;

drop index org_area_switch_his_idx;

alter table d_org_area_switch_his
   drop primary key cascade;

drop table d_org_area_switch_his cascade constraints;

drop index dprd_rpdx;

alter table d_plan_road_detail
   drop primary key cascade;

drop table d_plan_road_detail cascade constraints;

drop index dpri_epid;

drop index dpri_spid;

alter table d_plan_road_info
   drop primary key cascade;

drop table d_plan_road_info cascade constraints;

drop index d_term_tid;

drop index D_TINFO_TYPEID;

alter table d_term_info
   drop primary key cascade;

drop table d_term_info cascade constraints;

drop index d_term_his_tid;

drop index d_term_his_tidno;

alter table d_term_info_his
   drop primary key cascade;

drop table d_term_info_his cascade constraints;

drop index alarm_s_vid;

alter table d_ve_alarm_switch
   drop primary key cascade;

drop table d_ve_alarm_switch cascade constraints;

drop index alarm_s_his_vidno;

drop index alarm_s_his_vid;

alter table d_ve_alarm_switch_his
   drop primary key cascade;

drop table d_ve_alarm_switch_his cascade constraints;

drop index ve_area_speed_idx;

drop index ve_area_idnox;

drop table d_ve_area_ovspeed cascade constraints;

drop index ve_area_sphis_vidnox;

drop index ve_area_sphis_idx;

alter table d_ve_area_ovspeed_his
   drop primary key cascade;

drop table d_ve_area_ovspeed_his cascade constraints;

drop index dvas_ve_idx;

drop index ve_area_idx;

drop table d_ve_area_switch cascade constraints;

drop index ve_area_switch_his_idx;

alter table d_ve_area_switch_his
   drop primary key cascade;

drop table d_ve_area_switch_his cascade constraints;

drop index d_ve_osp_veid;

alter table d_ve_over_speed
   drop primary key cascade;

drop table d_ve_over_speed cascade constraints;

drop index dvosh_veidx;

drop index dvosh_veid_no;

alter table d_ve_over_speed_his
   drop primary key cascade;

drop table d_ve_over_speed_his cascade constraints;

alter table d_ve_tank
   drop primary key cascade;

drop table d_ve_tank cascade constraints;

alter table d_ve_tank_his
   drop primary key cascade;

drop table d_ve_tank_his cascade constraints;

drop index ve_camera_veid;

alter table d_vehicle_camera
   drop primary key cascade;

drop table d_vehicle_camera cascade constraints;

drop index dvch_ved_id;

drop index dvch_ve_id;

drop index dvch_veid_no;

alter table d_vehicle_camera_his
   drop primary key cascade;

drop table d_vehicle_camera_his cascade constraints;

drop index dvl_ve_lis;

drop index dvl_ve_id;

alter table d_vehicle_lis
   drop primary key cascade;

drop table d_vehicle_lis cascade constraints;

drop index dvlh_ve_lis_no;

drop index dvlh_ve_lis;

drop index dvlh_ve_id;

drop table d_vehicle_lis_his cascade constraints;

drop index vehicle_idx;

alter table d_vehicle_msg
   drop primary key cascade;

drop table d_vehicle_msg cascade constraints;

drop index dvmh_idnox;

drop index dvmh_idx;

alter table d_vehicle_msg_his
   drop primary key cascade;

drop table d_vehicle_msg_his cascade constraints;

drop index ve_term_veidno;

drop index ve_term_simidx;

drop index ve_term_trmidx;

drop index ve_term_veidx;

alter table d_vehicle_term
   drop primary key cascade;

drop table d_vehicle_term cascade constraints;

drop index dvt_dy_sid;

drop index dvt_dy_tid;

drop index dvt_dy_veid;

drop index dvt_dy_veidno;

alter table d_vehicle_term_dy
   drop primary key cascade;

drop table d_vehicle_term_dy cascade constraints;

drop index ve_term_his_veidx;

drop index ve_term_his_simidx;

drop index ve_term_his_trmidx;

drop index ve_term_his_veidnox;

alter table d_vehicle_term_his
   drop primary key cascade;

drop table d_vehicle_term_his cascade constraints;

alter table s_alarm_code
   drop primary key cascade;

drop table s_alarm_code cascade constraints;

drop index sdp_rolex;

alter table s_data_permission
   drop primary key cascade;

drop table s_data_permission cascade constraints;

drop index sd_parid;

drop index sd_tcd;

alter table s_dict
   drop primary key cascade;

drop table s_dict cascade constraints;

drop index sd_parid2;

drop index sd_tcd2;

alter table s_dict_his
   drop primary key cascade;

drop table s_dict_his cascade constraints;

alter table s_func
   drop primary key cascade;

drop table s_func cascade constraints;

drop index sfh_idx;

drop table s_func_his cascade constraints;

drop index sorg_osnx;

drop index sorg_onx;

drop index sorg_pidx;

alter table s_org_info
   drop primary key cascade;

drop table s_org_info cascade constraints;

drop index s_parent_idx;

alter table s_permission
   drop primary key cascade;

drop table s_permission cascade constraints;

drop index srf_rf_idx;

drop table s_role_func cascade constraints;

alter table s_role_info
   drop primary key cascade;

drop table s_role_info cascade constraints;

alter table s_role_permission
   drop primary key cascade;

drop table s_role_permission cascade constraints;

alter table s_service_addr
   drop primary key cascade;

drop table s_service_addr cascade constraints;

drop index sudp_uidx;

alter table s_user_data_permission
   drop primary key cascade;

drop table s_user_data_permission cascade constraints;

drop index su_role_uidx;

alter table s_user_role
   drop primary key cascade;

drop table s_user_role cascade constraints;

drop index w_alarm_mdriveid;

drop index w_alarm_proc_by;

drop index w_alarm_typex;

drop index w_alarm_veidnox;

drop index w_alarm_ve_idx;

drop index w_alarm_time_idx;

drop table w_alarm_data cascade constraints;

drop index vei_alarm_vidnox;

drop index vei_alarm_time;

drop index vei_alarm_vehiid;

drop index vei_alarm_idx;

drop table w_alarm_evidence cascade constraints;

drop index wll_ltx;

drop index wll_phx;

drop index wll_ucdx;

drop table w_login_log cascade constraints;

drop index log_table_x;

drop index log_type_x;

drop index log_bill_x;

drop index log_time_x;

drop index log_user_x;

alter table w_oper_log
   drop primary key cascade;

drop table w_oper_log cascade constraints;

drop sequence seq_alarm_id;

drop sequence seq_area_point_id;

drop sequence seq_del_term;

drop sequence seq_del_ve_term;

drop sequence seq_dict_id;

drop sequence seq_dl_id;

drop sequence seq_dvl_no;

drop sequence seq_id_card_idc;

drop sequence seq_opr_log;

drop sequence seq_plan_road_det_id;

drop sequence seq_plan_road_id;

drop sequence seq_s_func_id;

drop sequence seq_srv_addr_id;

drop sequence seq_term_id_no;

drop sequence seq_ve_bind_no;

drop sequence seq_ve_camera_id;

drop sequence seq_ve_id_no;

create sequence seq_alarm_id
increment by 1
start with 10000
 maxvalue 99999
cycle;

create sequence seq_area_point_id
increment by 1
start with 1000
nocycle;

create sequence seq_del_term
increment by 1
start with 10000
nocycle;

create sequence seq_del_ve_term
increment by 1
start with 10000
nocycle;

create sequence seq_dict_id
increment by 1
start with 1000
nocycle;

create sequence seq_dl_id
increment by 1
start with 1000
nocycle;

create sequence seq_dvl_no
increment by 1
start with 1000
nocycle;

create sequence seq_id_card_idc
increment by 1
start with 1000
nocycle;

create sequence seq_opr_log
increment by 1
start with 10000
nocycle;

create sequence seq_plan_road_det_id
increment by 1
start with 100
nocycle;

create sequence seq_plan_road_id
increment by 1
start with 1000
nocycle;

create sequence seq_s_func_id
increment by 1
start with 1000
nocycle;

create sequence seq_srv_addr_id
increment by 1
start with 1000
nocycle;

create sequence seq_term_id_no
increment by 1
start with 10000
nocycle;

create sequence seq_ve_bind_no
increment by 1
start with 10000
nocycle;

create sequence seq_ve_camera_id
increment by 1
start with 1000
nocycle;

create sequence seq_ve_id_no
increment by 1
start with 100000
nocycle;

/*==============================================================*/
/* Table: d_app_user_msg                                        */
/*==============================================================*/
create table d_app_user_msg (
   app_user_id          VARCHAR2(32)          not null,
   user_id              NUMBER(16)            not null,
   user_code            VARCHAR2(32)          not null,
   ph_no                VARCHAR2(16)          not null,
   wx_open_id           VARCHAR2(32),
   union_id             VARCHAR2(32),
   wx_pub_open_id       VARCHAR2(32),
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_app_user_msg is
'记录通过APP或者微信小程序登录的用户微信ID';

comment on column d_app_user_msg.app_user_id is
'主键 - IdType.ASSIGN_ID type = IdType.ASSIGN_ID 雪花ID自动生成';

comment on column d_app_user_msg.user_id is
'登录用户表中user_id';

comment on column d_app_user_msg.user_code is
'登录用户表中用户编码';

comment on column d_app_user_msg.ph_no is
'用户手机号';

comment on column d_app_user_msg.wx_open_id is
'微信小程序-用户OpenId';

comment on column d_app_user_msg.union_id is
'用户在开放平台的唯一标识符';

comment on column d_app_user_msg.wx_pub_open_id is
'微信公众号-用户OpenId';

comment on column d_app_user_msg.delete_flag is
'删除标志，0 正常，1 删除';

comment on column d_app_user_msg.create_time is
'数据创建时间';

comment on column d_app_user_msg.create_by is
'数据创建人';

comment on column d_app_user_msg.modify_time is
'数据修改时间';

comment on column d_app_user_msg.modify_by is
'数据修改人';

comment on column d_app_user_msg.note_msg is
'备注消息';

alter table d_app_user_msg
   add constraint PK_D_APP_USER_MSG primary key (app_user_id);

/*==============================================================*/
/* Index: daum_uid                                              */
/*==============================================================*/
create index daum_uid on d_app_user_msg (
   user_id ASC
);

/*==============================================================*/
/* Index: daum_ucode                                            */
/*==============================================================*/
create index daum_ucode on d_app_user_msg (
   user_code ASC
);

/*==============================================================*/
/* Index: daum_phno                                             */
/*==============================================================*/
create index daum_phno on d_app_user_msg (
   ph_no ASC
);

/*==============================================================*/
/* Index: daum_wx_oid                                           */
/*==============================================================*/
create index daum_wx_oid on d_app_user_msg (
   wx_open_id ASC
);

/*==============================================================*/
/* Index: daum_wx_p_oid                                         */
/*==============================================================*/
create index daum_wx_p_oid on d_app_user_msg (
   wx_pub_open_id ASC
);

/*==============================================================*/
/* Index: daum_wx_uid                                           */
/*==============================================================*/
create index daum_wx_uid on d_app_user_msg (
   union_id ASC
);

/*==============================================================*/
/* Table: d_area_msg                                            */
/*==============================================================*/
create table d_area_msg (
   area_id              NUMBER(8)             not null,
   area_name            VARCHAR2(256)         not null,
   area_type            NUMBER(1)            default 1  not null,
   org_id               NUMBER(18)            not null,
   wgs84_ld_lon         NUMBER(16,6),
   wgs84_ld_lat         NUMBER(16,6),
   wgs84_rt_lon         NUMBER(16,6),
   wgs84_rt_lat         NUMBER(16,6),
   bsh_ld_lon           NUMBER(16,6),
   bsh_ld_lat           NUMBER(16,6),
   bsh_rt_lon           NUMBER(16,6),
   bsh_rt_lat           NUMBER(16,6),
   wgs84_center_lon     NUMBER(16,6),
   wgs84_center_lat     NUMBER(16,6),
   bsh_center_lon       NUMBER(16,6),
   bsh_center_lat       NUMBER(16,6),
   area_radius          NUMBER(12,2)         default 0,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_area_msg is
'记录区域信息
可以记录 圆形、矩形、多边形
多边形要在d_area_point表中查找具体信息。';

comment on column d_area_msg.area_id is
'取自seq_area_id';

comment on column d_area_msg.area_name is
'区域中文名称';

comment on column d_area_msg.area_type is
'1 (圆形) , 2 (矩形),3 (多边形)';

comment on column d_area_msg.org_id is
'组织机构编码';

comment on column d_area_msg.wgs84_ld_lon is
'wgs84经度左下';

comment on column d_area_msg.wgs84_ld_lat is
'wgs84纬度左下';

comment on column d_area_msg.wgs84_rt_lon is
'wgs84经度右上';

comment on column d_area_msg.wgs84_rt_lat is
'wgs84纬度右上';

comment on column d_area_msg.bsh_ld_lon is
'宝石花经度左下';

comment on column d_area_msg.bsh_ld_lat is
'宝石花纬度左下';

comment on column d_area_msg.bsh_rt_lon is
'宝石花经度右上';

comment on column d_area_msg.bsh_rt_lat is
'宝石花纬度右上';

comment on column d_area_msg.wgs84_center_lon is
'WGS84 坐标系中心点经度';

comment on column d_area_msg.wgs84_center_lat is
'WGS84 坐标系中心点纬度';

comment on column d_area_msg.bsh_center_lon is
'宝石花坐标系中心点经度';

comment on column d_area_msg.bsh_center_lat is
'宝石花坐标系中心点纬度';

comment on column d_area_msg.area_radius is
'圆形围栏半径，单位米；0 = 非圆形区域';

comment on column d_area_msg.create_time is
'RecordTime:记录时间';

comment on column d_area_msg.create_by is
'Recordor:记录人';

comment on column d_area_msg.modify_time is
'ModifyTime:修改时间';

comment on column d_area_msg.modify_by is
'Modifier:修改人';

comment on column d_area_msg.note_msg is
'记录区域使用说明';

alter table d_area_msg
   add constraint PK_D_AREA_MSG primary key (area_id);

/*==============================================================*/
/* Index: dam_orgx                                              */
/*==============================================================*/
create index dam_orgx on d_area_msg (
   org_id ASC
);

/*==============================================================*/
/* Table: d_area_msg_his                                        */
/*==============================================================*/
create table d_area_msg_his (
   del_id_no            VARCHAR2(36)          not null,
   area_id              NUMBER(8)             not null,
   area_name            VARCHAR2(256)         not null,
   area_type            NUMBER(1)            default 1  not null,
   org_id               NUMBER(18)            not null,
   wgs84_ld_lon         NUMBER(16,6),
   wgs84_ld_lat         NUMBER(16,6),
   wgs84_rt_lon         NUMBER(16,6),
   wgs84_rt_lat         NUMBER(16,6),
   bsh_ld_lon           NUMBER(16,6),
   bsh_ld_lat           NUMBER(16,6),
   bsh_rt_lon           NUMBER(16,6),
   bsh_rt_lat           NUMBER(16,6),
   wgs84_center_lon     NUMBER(16,6),
   wgs84_center_lat     NUMBER(16,6),
   bsh_center_lon       NUMBER(16,6),
   bsh_center_lat       NUMBER(16,6),
   area_radius          NUMBER(12,2)         default 0,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_area_msg_his is
'记录区域历史信息
可以记录 圆形、矩形、多边形
多边形要在d_area_point表中查找具体信息。';

comment on column d_area_msg_his.del_id_no is
'操作流水号';

comment on column d_area_msg_his.area_id is
'取自seq_area_id';

comment on column d_area_msg_his.area_name is
'区域中文名称';

comment on column d_area_msg_his.area_type is
'1 (圆形) , 2 (矩形),3 (多边形)';

comment on column d_area_msg_his.org_id is
'组织机构编码';

comment on column d_area_msg_his.wgs84_ld_lon is
'wgs84经度左下';

comment on column d_area_msg_his.wgs84_ld_lat is
'wgs84纬度左下';

comment on column d_area_msg_his.wgs84_rt_lon is
'wgs84经度右上';

comment on column d_area_msg_his.wgs84_rt_lat is
'wgs84纬度右上';

comment on column d_area_msg_his.bsh_ld_lon is
'宝石花经度左下';

comment on column d_area_msg_his.bsh_ld_lat is
'宝石花纬度左下';

comment on column d_area_msg_his.bsh_rt_lon is
'宝石花经度右上';

comment on column d_area_msg_his.bsh_rt_lat is
'宝石花纬度右上';

comment on column d_area_msg_his.wgs84_center_lon is
'WGS84 坐标系中心点经度';

comment on column d_area_msg_his.wgs84_center_lat is
'WGS84 坐标系中心点纬度';

comment on column d_area_msg_his.bsh_center_lon is
'宝石花坐标系中心点经度';

comment on column d_area_msg_his.bsh_center_lat is
'宝石花坐标系中心点纬度';

comment on column d_area_msg_his.area_radius is
'圆形围栏半径，单位米；0 = 非圆形区域';

comment on column d_area_msg_his.create_time is
'RecordTime:记录时间';

comment on column d_area_msg_his.create_by is
'Recordor:记录人';

comment on column d_area_msg_his.modify_time is
'ModifyTime:修改时间';

comment on column d_area_msg_his.modify_by is
'Modifier:修改人';

comment on column d_area_msg_his.note_msg is
'记录区域使用说明';

comment on column d_area_msg_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_area_msg_his.op_by is
'操作人';

comment on column d_area_msg_his.op_time is
'操作时间';

alter table d_area_msg_his
   add constraint PK_D_AREA_MSG_HIS primary key (del_id_no);

/*==============================================================*/
/* Index: damh_orgx2                                            */
/*==============================================================*/
create index damh_orgx2 on d_area_msg_his (
   org_id ASC
);

/*==============================================================*/
/* Index: damh_aidx                                             */
/*==============================================================*/
create index damh_aidx on d_area_msg_his (
   area_id ASC
);

/*==============================================================*/
/* Table: d_area_point                                          */
/*==============================================================*/
create table d_area_point (
   point_id             NUMBER(12)            not null,
   area_id              NUMBER(8)             not null,
   point_sort           NUMBER(4)             not null,
   wgs84_lon            NUMBER(16,6),
   wgs84_lat            NUMBER(16,6),
   bsh_lon              NUMBER(16,6),
   bsh_lat              NUMBER(16,6),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_area_point is
'电子围栏 多边形顶点子表;d_area_msg(area_type=3多边形)使用本表存储顶点;point_sort保存绘制顺序;
用途:存储多边形电子围栏每个顶点,一条区域 (d_area_msg.area_id) 对应 N 条顶点记录';

comment on column d_area_point.point_id is
'顶点主键ID，取自seq_area_point_id';

comment on column d_area_point.area_id is
'关联主表d_area_msg.area_id';

comment on column d_area_point.point_sort is
'顶点顺序号，从1开始递增，决定多边形轮廓绘制顺序';

comment on column d_area_point.wgs84_lon is
'WGS84 坐标系经度';

comment on column d_area_point.wgs84_lat is
'WGS84 坐标系纬度';

comment on column d_area_point.bsh_lon is
'宝石花坐标系经度';

comment on column d_area_point.bsh_lat is
'宝石花坐标系纬度';

comment on column d_area_point.create_time is
'RecordTime:记录时间';

comment on column d_area_point.create_by is
'Recordor:记录人';

comment on column d_area_point.modify_time is
'ModifyTime:修改时间';

comment on column d_area_point.modify_by is
'Modifier:修改人';

comment on column d_area_point.note_msg is
'记录区域使用说明';

alter table d_area_point
   add constraint PK_D_AREA_POINT primary key (point_id);

/*==============================================================*/
/* Index: dap_areaid                                            */
/*==============================================================*/
create index dap_areaid on d_area_point (
   area_id ASC
);

/*==============================================================*/
/* Table: d_area_point_his                                      */
/*==============================================================*/
create table d_area_point_his (
   del_id_no            VARCHAR2(36)          not null,
   point_id             NUMBER(12)            not null,
   area_id              NUMBER(8)             not null,
   point_sort           NUMBER(4)             not null,
   wgs84_lon            NUMBER(16,6),
   wgs84_lat            NUMBER(16,6),
   bsh_lon              NUMBER(16,6),
   bsh_lat              NUMBER(16,6),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_area_point_his is
'''电子围栏‑多边形顶点子表；d_area_msg(area_type=3多边形)使用本表存储顶点；point_sort保存绘制顺序'';
用途:存储多边形电子围栏每个顶点,一条区域 (d_area_msg.area_id) 对应 N 条顶点记录';

comment on column d_area_point_his.del_id_no is
'取自UUID';

comment on column d_area_point_his.point_id is
'顶点主键ID，取自seq_area_point_id';

comment on column d_area_point_his.area_id is
'关联主表s_area_msg.area_id';

comment on column d_area_point_his.point_sort is
'顶点顺序号，从1开始递增，决定多边形轮廓绘制顺序';

comment on column d_area_point_his.wgs84_lon is
'WGS84 坐标系经度';

comment on column d_area_point_his.wgs84_lat is
'WGS84 坐标系纬度';

comment on column d_area_point_his.bsh_lon is
'宝石花坐标系经度';

comment on column d_area_point_his.bsh_lat is
'宝石花坐标系纬度';

comment on column d_area_point_his.create_time is
'RecordTime:记录时间';

comment on column d_area_point_his.create_by is
'Recordor:记录人';

comment on column d_area_point_his.modify_time is
'ModifyTime:修改时间';

comment on column d_area_point_his.modify_by is
'Modifier:修改人';

comment on column d_area_point_his.note_msg is
'记录区域使用说明';

comment on column d_area_point_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_area_point_his.op_by is
'操作人';

comment on column d_area_point_his.op_time is
'操作时间';

alter table d_area_point_his
   add constraint PK_D_AREA_POINT_HIS primary key (del_id_no);

/*==============================================================*/
/* Index: dap_areaid2                                           */
/*==============================================================*/
create index dap_areaid2 on d_area_point_his (
   area_id ASC
);

/*==============================================================*/
/* Table: d_driver_lis                                          */
/*==============================================================*/
create table d_driver_lis (
   dl_id                NUMBER(12)            not null,
   emp_id               NUMBER(16),
   user_id              NUMBER(16),
   license_no           VARCHAR2(32)          not null,
   gender               VARCHAR2(4)           not null,
   nationality          VARCHAR2(64),
   lis_address          VARCHAR2(256),
   lis_birthday         VARCHAR2(32),
   license_type         VARCHAR2(64)          not null,
   issue_org            VARCHAR2(128)         not null,
   issue_date           VARCHAR2(32)          not null,
   valid_start_date     VARCHAR2(32)          not null,
   valid_end_date       VARCHAR2(32)          not null,
   score                NUMBER(3)            default 0,
   status               VARCHAR2(64)         default '正常',
   archive_no           VARCHAR2(32),
   check_date           VARCHAR2(32),
   next_check_date      VARCHAR2(32),
   file_url             VARCHAR2(512),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_driver_lis is
'记录用户驾驶证信息';

comment on column d_driver_lis.dl_id is
'主键，流水号，取自seq_dl_id';

comment on column d_driver_lis.emp_id is
'关联员工表 d_employee_msg.id_no';

comment on column d_driver_lis.user_id is
'登录用户ID，关联d_login_user.user_id';

comment on column d_driver_lis.license_no is
'驾驶证号（身份证号，全国唯一）';

comment on column d_driver_lis.gender is
'性别，男 女';

comment on column d_driver_lis.nationality is
'驾驶证国籍';

comment on column d_driver_lis.lis_address is
'驾驶证上住址';

comment on column d_driver_lis.lis_birthday is
'出生年月';

comment on column d_driver_lis.license_type is
'准驾车型：A1/A2/A3/B1/B2/C1/C2 等，关联s_dict dict_type=LICENSE_TYPE';

comment on column d_driver_lis.issue_org is
'发证机关';

comment on column d_driver_lis.issue_date is
'初次领证日期';

comment on column d_driver_lis.valid_start_date is
'本次有效期起始';

comment on column d_driver_lis.valid_end_date is
'有效期截止';

comment on column d_driver_lis.score is
'当前记分 0~12';

comment on column d_driver_lis.status is
'证件状态：正常/暂扣/吊销/过期/注销，s_dict dict_type=LICENSE_STATUS';

comment on column d_driver_lis.archive_no is
'档案编号';

comment on column d_driver_lis.check_date is
'审验日期';

comment on column d_driver_lis.next_check_date is
'下次审验日期';

comment on column d_driver_lis.file_url is
'驾驶证照片/附件存储地址';

comment on column d_driver_lis.create_time is
'数据创建时间';

comment on column d_driver_lis.create_by is
'数据创建人';

comment on column d_driver_lis.modify_time is
'数据修改时间';

comment on column d_driver_lis.modify_by is
'数据修改人';

comment on column d_driver_lis.note_msg is
'备注消息';

alter table d_driver_lis
   add constraint PK_D_DRIVER_LIS primary key (dl_id);

/*==============================================================*/
/* Index: ddl_l_no                                              */
/*==============================================================*/
create unique index ddl_l_no on d_driver_lis (
   license_no ASC
);

/*==============================================================*/
/* Index: ddl_emp_id                                            */
/*==============================================================*/
create index ddl_emp_id on d_driver_lis (
   emp_id ASC
);

/*==============================================================*/
/* Index: ddl_user_id                                           */
/*==============================================================*/
create index ddl_user_id on d_driver_lis (
   user_id ASC
);

/*==============================================================*/
/* Table: d_driver_lis_his                                      */
/*==============================================================*/
create table d_driver_lis_his (
   dl_id                NUMBER(12)            not null,
   emp_id               NUMBER(16),
   user_id              NUMBER(16),
   license_no           VARCHAR2(32)          not null,
   gender               VARCHAR2(4)           not null,
   nationality          VARCHAR2(64),
   lis_address          VARCHAR2(256),
   lis_birthday         VARCHAR2(32),
   license_type         VARCHAR2(64)          not null,
   issue_org            VARCHAR2(128)         not null,
   issue_date           VARCHAR2(32)          not null,
   valid_start_date     VARCHAR2(32)          not null,
   valid_end_date       VARCHAR2(32)          not null,
   score                NUMBER(3)            default 0,
   status               VARCHAR2(64)         default '正常',
   archive_no           VARCHAR2(32),
   check_date           VARCHAR2(32),
   next_check_date      VARCHAR2(32),
   file_url             VARCHAR2(512),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_driver_lis_his is
'记录用户驾驶证历史信息';

comment on column d_driver_lis_his.dl_id is
'主键，流水号，取自seq_dl_id';

comment on column d_driver_lis_his.emp_id is
'关联员工表 d_employee_msg.id_no';

comment on column d_driver_lis_his.user_id is
'登录用户ID，关联d_login_user.user_id';

comment on column d_driver_lis_his.license_no is
'驾驶证号（身份证号，全国唯一）';

comment on column d_driver_lis_his.gender is
'性别，男 女';

comment on column d_driver_lis_his.nationality is
'驾驶证国籍';

comment on column d_driver_lis_his.lis_address is
'驾驶证上住址';

comment on column d_driver_lis_his.lis_birthday is
'出生年月';

comment on column d_driver_lis_his.license_type is
'准驾车型：A1/A2/A3/B1/B2/C1/C2 等，关联s_dict dict_type=LICENSE_TYPE';

comment on column d_driver_lis_his.issue_org is
'发证机关';

comment on column d_driver_lis_his.issue_date is
'初次领证日期';

comment on column d_driver_lis_his.valid_start_date is
'本次有效期起始';

comment on column d_driver_lis_his.valid_end_date is
'有效期截止';

comment on column d_driver_lis_his.score is
'当前记分 0~12';

comment on column d_driver_lis_his.status is
'证件状态：正常/暂扣/吊销/过期/注销，s_dict dict_type=LICENSE_STATUS';

comment on column d_driver_lis_his.archive_no is
'档案编号';

comment on column d_driver_lis_his.check_date is
'审验日期';

comment on column d_driver_lis_his.next_check_date is
'下次审验日期';

comment on column d_driver_lis_his.file_url is
'驾驶证照片/附件存储地址';

comment on column d_driver_lis_his.create_time is
'数据创建时间';

comment on column d_driver_lis_his.create_by is
'数据创建人';

comment on column d_driver_lis_his.modify_time is
'数据修改时间';

comment on column d_driver_lis_his.modify_by is
'数据修改人';

comment on column d_driver_lis_his.note_msg is
'备注消息';

comment on column d_driver_lis_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_driver_lis_his.op_by is
'操作人';

comment on column d_driver_lis_his.op_time is
'操作时间';

/*==============================================================*/
/* Index: ddl_his_l_no                                          */
/*==============================================================*/
create unique index ddl_his_l_no on d_driver_lis_his (
   license_no ASC
);

/*==============================================================*/
/* Index: ddl_his_emp_id                                        */
/*==============================================================*/
create index ddl_his_emp_id on d_driver_lis_his (
   emp_id ASC
);

/*==============================================================*/
/* Index: ddl_his_user_id                                       */
/*==============================================================*/
create index ddl_his_user_id on d_driver_lis_his (
   user_id ASC
);

/*==============================================================*/
/* Index: ddl_his_dl_id                                         */
/*==============================================================*/
create index ddl_his_dl_id on d_driver_lis_his (
   dl_id ASC
);

/*==============================================================*/
/* Table: d_employee_msg                                        */
/*==============================================================*/
create table d_employee_msg (
   id_no                NUMBER(16)            not null,
   emp_name             VARCHAR2(64)          not null,
   emp_sex              NUMBER(1)            default 1  not null,
   ph_no                VARCHAR2(16)          not null,
   org_id               NUMBER(18)            not null,
   emp_type             VARCHAR2(64)          not null,
   ic_card              VARCHAR2(42),
   driver_license_no    VARCHAR2(64),
   license_valid_date   DATE,
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_employee_msg is
'员工信息表';

comment on column d_employee_msg.id_no is
'主键ID，为了查询删除方便';

comment on column d_employee_msg.emp_name is
'姓名';

comment on column d_employee_msg.emp_sex is
'性别，1 男 2 女';

comment on column d_employee_msg.ph_no is
'手机号';

comment on column d_employee_msg.org_id is
'归属组织';

comment on column d_employee_msg.emp_type is
'员工类型';

comment on column d_employee_msg.ic_card is
'司机ic卡号';

comment on column d_employee_msg.driver_license_no is
'驾驶证号';

comment on column d_employee_msg.license_valid_date is
'驾驶证到期时间';

comment on column d_employee_msg.delete_flag is
'删除标志，0 正常，1 删除';

comment on column d_employee_msg.create_time is
'数据创建时间';

comment on column d_employee_msg.create_by is
'数据创建人';

comment on column d_employee_msg.modify_time is
'数据修改时间';

comment on column d_employee_msg.modify_by is
'数据修改人';

comment on column d_employee_msg.note_msg is
'备注消息';

alter table d_employee_msg
   add constraint PK_D_EMPLOYEE_MSG primary key (id_no);

/*==============================================================*/
/* Table: d_id_card                                             */
/*==============================================================*/
create table d_id_card (
   idc_id               NUMBER(12)            not null,
   emp_id               NUMBER(16),
   user_id              NUMBER(16),
   id_card_no           VARCHAR2(24)          not null,
   full_name            VARCHAR2(64)          not null,
   gender               VARCHAR2(4)           not null,
   nation               VARCHAR2(32)          not null,
   birth_date           VARCHAR2(16)          not null,
   address              VARCHAR2(256)         not null,
   issue_org            VARCHAR2(128),
   valid_start_date     VARCHAR2(16),
   valid_end_date       VARCHAR2(16),
   is_long_term         NUMBER(1)            default 0,
   front_img_url        VARCHAR2(512),
   back_img_url         VARCHAR2(512),
   ocr_raw_json         CLOB,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_id_card is
'适配OCR识别结果,关联d_emp员工表，支持正反面OCR识别入库，和驾驶证表分开，各司其职';

comment on column d_id_card.idc_id is
'流水号，取自seq_id_card_idc';

comment on column d_id_card.emp_id is
'关联员工表 d_employee_msg.id_no';

comment on column d_id_card.user_id is
'登录用户ID，关联d_login_user.user_id';

comment on column d_id_card.id_card_no is
'身份证号码';

comment on column d_id_card.full_name is
'姓名';

comment on column d_id_card.gender is
'性别,男 女';

comment on column d_id_card.nation is
'民族';

comment on column d_id_card.birth_date is
'出生日期';

comment on column d_id_card.address is
'住址（OCR识别长文本）';

comment on column d_id_card.issue_org is
'签发机关（反面）';

comment on column d_id_card.valid_start_date is
'有效期限起始';

comment on column d_id_card.valid_end_date is
'有效期限截止；长期有效填NULL';

comment on column d_id_card.is_long_term is
'是否长期有效：1长期 0有限期';

comment on column d_id_card.front_img_url is
'身份证正面图片地址';

comment on column d_id_card.back_img_url is
'身份证反面图片地址';

comment on column d_id_card.ocr_raw_json is
'OCR原始返回完整JSON（用于核对、溯源识别结果，非常关键）';

comment on column d_id_card.create_time is
'数据创建时间';

comment on column d_id_card.create_by is
'数据创建人';

comment on column d_id_card.modify_time is
'数据修改时间';

comment on column d_id_card.modify_by is
'数据修改人';

comment on column d_id_card.note_msg is
'备注消息';

alter table d_id_card
   add constraint PK_D_ID_CARD primary key (idc_id);

/*==============================================================*/
/* Index: dic_iccid                                             */
/*==============================================================*/
create unique index dic_iccid on d_id_card (
   id_card_no ASC
);

/*==============================================================*/
/* Index: dic_emp_id                                            */
/*==============================================================*/
create index dic_emp_id on d_id_card (
   emp_id ASC
);

/*==============================================================*/
/* Index: dic_user_id                                           */
/*==============================================================*/
create index dic_user_id on d_id_card (
   user_id ASC
);

/*==============================================================*/
/* Table: d_id_card_his                                         */
/*==============================================================*/
create table d_id_card_his (
   idc_id               NUMBER(12)            not null,
   emp_id               NUMBER(16),
   user_id              NUMBER(16),
   id_card_no           VARCHAR2(24)          not null,
   full_name            VARCHAR2(64)          not null,
   gender               VARCHAR2(4)           not null,
   nation               VARCHAR2(32)          not null,
   birth_date           VARCHAR2(16)          not null,
   address              VARCHAR2(256)         not null,
   issue_org            VARCHAR2(128),
   valid_start_date     VARCHAR2(16),
   valid_end_date       VARCHAR2(16),
   is_long_term         NUMBER(1)            default 0,
   front_img_url        VARCHAR2(512),
   back_img_url         VARCHAR2(512),
   ocr_raw_json         CLOB,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_id_card_his is
'历史表。适配OCR识别结果,关联d_emp员工表，支持正反面OCR识别入库，和驾驶证表分开，各司其职';

comment on column d_id_card_his.idc_id is
'流水号，取自seq_id_card_idc';

comment on column d_id_card_his.emp_id is
'关联员工表 d_employee_msg.id_no';

comment on column d_id_card_his.user_id is
'登录用户ID，关联d_login_user.user_id';

comment on column d_id_card_his.id_card_no is
'身份证号码';

comment on column d_id_card_his.full_name is
'姓名';

comment on column d_id_card_his.gender is
'性别,男 女';

comment on column d_id_card_his.nation is
'民族';

comment on column d_id_card_his.birth_date is
'出生日期';

comment on column d_id_card_his.address is
'住址（OCR识别长文本）';

comment on column d_id_card_his.issue_org is
'签发机关（反面）';

comment on column d_id_card_his.valid_start_date is
'有效期限起始';

comment on column d_id_card_his.valid_end_date is
'有效期限截止；长期有效填NULL';

comment on column d_id_card_his.is_long_term is
'是否长期有效：1长期 0有限期';

comment on column d_id_card_his.front_img_url is
'身份证正面图片地址';

comment on column d_id_card_his.back_img_url is
'身份证反面图片地址';

comment on column d_id_card_his.ocr_raw_json is
'OCR原始返回完整JSON（用于核对、溯源识别结果，非常关键）';

comment on column d_id_card_his.create_time is
'数据创建时间';

comment on column d_id_card_his.create_by is
'数据创建人';

comment on column d_id_card_his.modify_time is
'数据修改时间';

comment on column d_id_card_his.modify_by is
'数据修改人';

comment on column d_id_card_his.note_msg is
'备注消息';

comment on column d_id_card_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_id_card_his.op_by is
'操作人';

comment on column d_id_card_his.op_time is
'操作时间';

alter table d_id_card_his
   add constraint PK_D_ID_CARD_HIS primary key (idc_id);

/*==============================================================*/
/* Index: dic_iccid2                                            */
/*==============================================================*/
create unique index dic_iccid2 on d_id_card_his (
   id_card_no ASC
);

/*==============================================================*/
/* Index: dic_emp_id2                                           */
/*==============================================================*/
create index dic_emp_id2 on d_id_card_his (
   emp_id ASC
);

/*==============================================================*/
/* Index: dic_user_id2                                          */
/*==============================================================*/
create index dic_user_id2 on d_id_card_his (
   user_id ASC
);

/*==============================================================*/
/* Table: d_login_user                                          */
/*==============================================================*/
create table d_login_user (
   user_id              NUMBER(16)            not null,
   user_code            VARCHAR2(32)          not null,
   ph_no                VARCHAR2(16)          not null,
   pass_word            VARCHAR2(64)          not null,
   e_mail               VARCHAR2(64),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_login_user is
'记录登录用户信息,变更或则删除都写入 d_login_user_his 表';

comment on column d_login_user.user_id is
'主键ID，为了查询删除方便';

comment on column d_login_user.user_code is
'用户编码';

comment on column d_login_user.ph_no is
'用户手机号';

comment on column d_login_user.pass_word is
'用户密码';

comment on column d_login_user.e_mail is
'用户电子邮箱';

comment on column d_login_user.create_time is
'数据创建时间';

comment on column d_login_user.create_by is
'数据创建人';

comment on column d_login_user.modify_time is
'数据修改时间';

comment on column d_login_user.modify_by is
'数据修改人';

comment on column d_login_user.note_msg is
'备注消息';

alter table d_login_user
   add constraint PK_D_LOGIN_USER primary key (user_id);

/*==============================================================*/
/* Index: dlu_ucdx                                              */
/*==============================================================*/
create unique index dlu_ucdx on d_login_user (
   user_code ASC
);

/*==============================================================*/
/* Index: dlu_phnox                                             */
/*==============================================================*/
create unique index dlu_phnox on d_login_user (
   ph_no ASC
);

/*==============================================================*/
/* Table: d_login_user_his                                      */
/*==============================================================*/
create table d_login_user_his (
   user_id              NUMBER(16)            not null,
   user_code            VARCHAR2(32)          not null,
   ph_no                VARCHAR2(16)          not null,
   pass_word            VARCHAR2(64)          not null,
   e_mail               VARCHAR2(64),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_login_user_his is
'记录历史登录用户信息';

comment on column d_login_user_his.user_id is
'主键ID，为了查询删除方便';

comment on column d_login_user_his.user_code is
'用户编码';

comment on column d_login_user_his.ph_no is
'用户手机号';

comment on column d_login_user_his.pass_word is
'用户密码';

comment on column d_login_user_his.e_mail is
'用户电子邮箱';

comment on column d_login_user_his.create_time is
'数据创建时间';

comment on column d_login_user_his.create_by is
'数据创建人';

comment on column d_login_user_his.modify_time is
'数据修改时间';

comment on column d_login_user_his.modify_by is
'数据修改人';

comment on column d_login_user_his.note_msg is
'备注消息';

comment on column d_login_user_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_login_user_his.op_by is
'操作人';

comment on column d_login_user_his.op_time is
'操作时间';

/*==============================================================*/
/* Index: dluh_ucdx                                             */
/*==============================================================*/
create index dluh_ucdx on d_login_user_his (
   user_code ASC
);

/*==============================================================*/
/* Index: dluh_phnox                                            */
/*==============================================================*/
create index dluh_phnox on d_login_user_his (
   ph_no ASC
);

/*==============================================================*/
/* Index: dluh_uidx                                             */
/*==============================================================*/
create index dluh_uidx on d_login_user_his (
   user_id ASC
);

/*==============================================================*/
/* Table: d_org_area_ovspeed                                    */
/*==============================================================*/
create table d_org_area_ovspeed (
   org_id               NUMBER(18)            not null,
   area_id              NUMBER(8)             not null,
   area_speed_id        NUMBER(4)            default 1  not null,
   is_photo             CHAR(1)              default '0'  not null,
   warn_speed           NUMBER(8),
   warm_duration        NUMBER(8),
   alarm_speed          NUMBER(8)             not null,
   alarm_duration2      NUMBER(8),
   begin_time           DATE                  not null,
   end_time             DATE                  not null,
   voice_times          NUMBER(4)            default 1  not null,
   voice_interval_time  NUMBER(4)            default 30,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_org_area_ovspeed is
'记录组织机构中车辆区域限速表
与组织机构表联动，如修改、删除组织机构，则修改、删除此表中该组织机构数据，移入历史表。';

comment on column d_org_area_ovspeed.org_id is
'组织机构编码';

comment on column d_org_area_ovspeed.area_id is
'区域编码，取自d_area_msg';

comment on column d_org_area_ovspeed.area_speed_id is
'1 不超过，2不低于';

comment on column d_org_area_ovspeed.is_photo is
'1拍照，0不拍照';

comment on column d_org_area_ovspeed.warn_speed is
'预警提示速度';

comment on column d_org_area_ovspeed.warm_duration is
'预警速度持续时间';

comment on column d_org_area_ovspeed.alarm_speed is
'报警速度';

comment on column d_org_area_ovspeed.alarm_duration2 is
'报警速度持续时间';

comment on column d_org_area_ovspeed.begin_time is
'此条记录生效时间';

comment on column d_org_area_ovspeed.end_time is
'此条记录失效时间';

comment on column d_org_area_ovspeed.voice_times is
'默认1次';

comment on column d_org_area_ovspeed.voice_interval_time is
'默认30秒，单位秒';

comment on column d_org_area_ovspeed.create_time is
'RecordTime:记录时间';

comment on column d_org_area_ovspeed.create_by is
'Recordor:记录人';

comment on column d_org_area_ovspeed.modify_time is
'ModifyTime:修改时间';

comment on column d_org_area_ovspeed.modify_by is
'Modifier:修改人';

comment on column d_org_area_ovspeed.note_msg is
'记录区域使用说明';

/*==============================================================*/
/* Index: org_area_speed_idx                                    */
/*==============================================================*/
create unique index org_area_speed_idx on d_org_area_ovspeed (
   org_id ASC,
   area_id ASC,
   area_speed_id ASC
);

/*==============================================================*/
/* Table: d_org_area_ovspeed_his                                */
/*==============================================================*/
create table d_org_area_ovspeed_his (
   del_org_area_spd_no  VARCHAR2(36)          not null,
   org_id               NUMBER(18)            not null,
   area_id              NUMBER(8)             not null,
   area_speed_id        NUMBER(4)            default 1  not null,
   is_photo             CHAR(1)              default '0'  not null,
   warn_speed           NUMBER(8),
   warm_duration        NUMBER(8),
   alarm_speed          NUMBER(8)             not null,
   alarm_duration2      NUMBER(8),
   begin_time           DATE                  not null,
   end_time             DATE                  not null,
   voice_times          NUMBER(4)            default 1  not null,
   voice_interval_time  NUMBER(4)            default 30,
   create_time          DATE                  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_org_area_ovspeed_his is
'记录组织机构中车辆区域限速表删除历史';

comment on column d_org_area_ovspeed_his.del_org_area_spd_no is
'取自UUID';

comment on column d_org_area_ovspeed_his.org_id is
'组织机构编码';

comment on column d_org_area_ovspeed_his.area_id is
'区域编码,取自 d_area_msg';

comment on column d_org_area_ovspeed_his.area_speed_id is
'1 不超过，2不低于';

comment on column d_org_area_ovspeed_his.is_photo is
'1拍照，0不拍照';

comment on column d_org_area_ovspeed_his.warn_speed is
'预警提示速度';

comment on column d_org_area_ovspeed_his.warm_duration is
'预警速度持续时间';

comment on column d_org_area_ovspeed_his.alarm_speed is
'报警速度';

comment on column d_org_area_ovspeed_his.alarm_duration2 is
'报警速度持续时间';

comment on column d_org_area_ovspeed_his.begin_time is
'此条记录生效时间';

comment on column d_org_area_ovspeed_his.end_time is
'此条记录失效时间';

comment on column d_org_area_ovspeed_his.voice_times is
'默认1次';

comment on column d_org_area_ovspeed_his.voice_interval_time is
'默认30秒，单位秒';

comment on column d_org_area_ovspeed_his.create_time is
'RecordTime:记录时间';

comment on column d_org_area_ovspeed_his.create_by is
'Recordor:记录人';

comment on column d_org_area_ovspeed_his.modify_time is
'ModifyTime:修改时间';

comment on column d_org_area_ovspeed_his.modify_by is
'Modifier:修改人';

comment on column d_org_area_ovspeed_his.note_msg is
'记录区域使用说明';

comment on column d_org_area_ovspeed_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_org_area_ovspeed_his.op_by is
'操作人';

comment on column d_org_area_ovspeed_his.op_time is
'操作时间';

alter table d_org_area_ovspeed_his
   add constraint PK_D_ORG_AREA_OVSPEED_HIS primary key (del_org_area_spd_no);

/*==============================================================*/
/* Index: org_area_speed_his_idx                                */
/*==============================================================*/
create index org_area_speed_his_idx on d_org_area_ovspeed_his (
   org_id ASC
);

/*==============================================================*/
/* Table: d_org_area_switch                                     */
/*==============================================================*/
create table d_org_area_switch (
   org_id               NUMBER(18)            not null,
   area_id              NUMBER(8)             not null,
   area_type_id         NUMBER(4)             not null,
   is_photo             CHAR(1)              default '0'  not null,
   alarm_duration       NUMBER(8)            default 1  not null,
   begin_time           DATE                  not null,
   end_time             DATE                  not null,
   voice_times          NUMBER(4)            default 1  not null,
   voice_interval_time  NUMBER(4)            default 30,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_org_area_switch is
'记录组织机构中的车辆进出区域报警开关
与组织机构表联动，如修改、删除组织机构，则修改、删除此表中该组织机构数据，移入历史表。';

comment on column d_org_area_switch.org_id is
'组织机构编码';

comment on column d_org_area_switch.area_id is
'区域编码，取 area_id_seq';

comment on column d_org_area_switch.area_type_id is
'1 禁止驶入，2禁止驶出';

comment on column d_org_area_switch.is_photo is
'1拍照，0不拍照';

comment on column d_org_area_switch.alarm_duration is
'达到持续时间后报警，单位为秒';

comment on column d_org_area_switch.begin_time is
'此条记录生效时间';

comment on column d_org_area_switch.end_time is
'此条记录失效时间';

comment on column d_org_area_switch.voice_times is
'默认1次';

comment on column d_org_area_switch.voice_interval_time is
'默认30秒，单位秒';

comment on column d_org_area_switch.create_time is
'RecordTime:记录时间';

comment on column d_org_area_switch.create_by is
'Recordor:记录人';

comment on column d_org_area_switch.modify_time is
'ModifyTime:修改时间';

comment on column d_org_area_switch.modify_by is
'Modifier:修改人';

comment on column d_org_area_switch.note_msg is
'记录区域使用说明';

/*==============================================================*/
/* Index: org_area_idx                                          */
/*==============================================================*/
create unique index org_area_idx on d_org_area_switch (
   org_id ASC,
   area_id ASC,
   area_type_id ASC
);

/*==============================================================*/
/* Index: org_idx                                               */
/*==============================================================*/
create index org_idx on d_org_area_switch (
   org_id ASC
);

/*==============================================================*/
/* Table: d_org_area_switch_his                                 */
/*==============================================================*/
create table d_org_area_switch_his (
   del_org_area_no      VARCHAR2(36)          not null,
   org_id               NUMBER(18)            not null,
   area_id              NUMBER(8)             not null,
   area_type_id         NUMBER(4)             not null,
   is_photo             CHAR(1)              default '0'  not null,
   alarm_duration       NUMBER(8)            default 1  not null,
   begin_time           DATE                  not null,
   end_time             DATE                  not null,
   voice_times          NUMBER(4)            default 1  not null,
   voice_interval_time  NUMBER(4)            default 30,
   create_time          DATE                  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_org_area_switch_his is
'记录组织机构中车辆进出区域报警开关删除情况';

comment on column d_org_area_switch_his.del_org_area_no is
'取自UUID';

comment on column d_org_area_switch_his.org_id is
'组织机构编码';

comment on column d_org_area_switch_his.area_id is
'区域编码，取 area_id_seq';

comment on column d_org_area_switch_his.area_type_id is
'1 禁止驶入，2禁止驶出';

comment on column d_org_area_switch_his.is_photo is
'1拍照，0不拍照';

comment on column d_org_area_switch_his.alarm_duration is
'达到持续时间后报警，单位为秒';

comment on column d_org_area_switch_his.begin_time is
'此条记录生效时间';

comment on column d_org_area_switch_his.end_time is
'此条记录失效时间';

comment on column d_org_area_switch_his.voice_times is
'默认1次';

comment on column d_org_area_switch_his.voice_interval_time is
'默认30秒，单位秒';

comment on column d_org_area_switch_his.create_time is
'RecordTime:记录时间';

comment on column d_org_area_switch_his.create_by is
'Recordor:记录人';

comment on column d_org_area_switch_his.modify_time is
'ModifyTime:修改时间';

comment on column d_org_area_switch_his.modify_by is
'Modifier:修改人';

comment on column d_org_area_switch_his.note_msg is
'记录区域使用说明';

comment on column d_org_area_switch_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_org_area_switch_his.op_by is
'操作人';

comment on column d_org_area_switch_his.op_time is
'操作时间';

alter table d_org_area_switch_his
   add constraint PK_D_ORG_AREA_SWITCH_HIS primary key (del_org_area_no);

/*==============================================================*/
/* Index: org_area_switch_his_idx                               */
/*==============================================================*/
create index org_area_switch_his_idx on d_org_area_switch_his (
   area_id ASC
);

/*==============================================================*/
/* Table: d_plan_road_detail                                    */
/*==============================================================*/
create table d_plan_road_detail (
   plan_road_detail_id  NUMBER(12)            not null,
   plan_road_id         NUMBER(8)             not null,
   road_object_id       NUMBER(12)            not null,
   kind                 VARCHAR2(128),
   width                VARCHAR2(128),
   path_name            VARCHAR2(128),
   speed                NUMBER(5),
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
)
   noparallel
    monitoring;

comment on table d_plan_road_detail is
'规划路线详情表，存储路线路段ID';

comment on column d_plan_road_detail.plan_road_detail_id is
'路线详情编码,取自seq_plan_road_det_id';

comment on column d_plan_road_detail.plan_road_id is
'规划路线唯一编码';

comment on column d_plan_road_detail.road_object_id is
'路网文件中的路线ID';

comment on column d_plan_road_detail.kind is
'路网文件中的道路等级';

comment on column d_plan_road_detail.width is
'路网文件中的道路宽度';

comment on column d_plan_road_detail.path_name is
'路网文件中的道路名称';

comment on column d_plan_road_detail.speed is
'路网文件中的道路限速值';

comment on column d_plan_road_detail.delete_flag is
'删除标志，0 正常，1 删除';

comment on column d_plan_road_detail.create_time is
'RecordTime:记录时间';

comment on column d_plan_road_detail.create_by is
'Recordor:记录人';

comment on column d_plan_road_detail.modify_time is
'ModifyTime:修改时间';

comment on column d_plan_road_detail.modify_by is
'Modifier:修改人';

alter table d_plan_road_detail
   add constraint D_PLAN_ROAD_DETAIL_PK primary key (plan_road_detail_id);

/*==============================================================*/
/* Index: dprd_rpdx                                             */
/*==============================================================*/
create index dprd_rpdx on d_plan_road_detail (
   plan_road_id ASC
);

/*==============================================================*/
/* Table: d_plan_road_info                                      */
/*==============================================================*/
create table d_plan_road_info (
   plan_road_id         NUMBER(8)             not null,
   wgs84_start_lon      NUMBER(16,6)          not null,
   wgs84_start_lat      NUMBER(16,6)          not null,
   wgs84_end_lon        NUMBER(16,6)          not null,
   wgs84_end_lat        NUMBER(16,6)          not null,
   bsh_start_lon        NUMBER(16,6)          not null,
   bsh_start_lat        NUMBER(16,6)          not null,
   bsh_end_lon          NUMBER(16,6)          not null,
   bsh_end_lat          NUMBER(16,6)          not null,
   start_name           VARCHAR2(128)         not null,
   end_name             VARCHAR2(128)         not null,
   start_poi_id         VARCHAR2(40)          not null,
   end_poi_id           VARCHAR2(40)          not null,
   delete_flag          NUMBER(1)             not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_plan_road_info is
'规划路线信息表，存储规划路线总体信息';

comment on column d_plan_road_info.plan_road_id is
'规划路线唯一编码,取自seq_plan_road_id';

comment on column d_plan_road_info.wgs84_start_lon is
'规划路线起点经度wgs84坐标';

comment on column d_plan_road_info.wgs84_start_lat is
'规划路线起点纬度wgs84坐标';

comment on column d_plan_road_info.wgs84_end_lon is
'规划路线终点经度wgs84坐标';

comment on column d_plan_road_info.wgs84_end_lat is
'规划路线终点纬度wgs84坐标';

comment on column d_plan_road_info.bsh_start_lon is
'规划路线起点经度宝石花坐标';

comment on column d_plan_road_info.bsh_start_lat is
'规划路线起点纬度宝石花坐标';

comment on column d_plan_road_info.bsh_end_lon is
'规划路线终点经度宝石花坐标';

comment on column d_plan_road_info.bsh_end_lat is
'规划路线终点纬度宝石花坐标';

comment on column d_plan_road_info.start_name is
'规划路线起点名称';

comment on column d_plan_road_info.end_name is
'规划路线终点名称';

comment on column d_plan_road_info.start_poi_id is
'起始业务点编码';

comment on column d_plan_road_info.end_poi_id is
'终点业务点编码';

comment on column d_plan_road_info.delete_flag is
'1为删除，0为正常';

comment on column d_plan_road_info.create_time is
'RecordTime:记录时间';

comment on column d_plan_road_info.create_by is
'Recordor:记录人';

comment on column d_plan_road_info.modify_time is
'ModifyTime:修改时间';

comment on column d_plan_road_info.modify_by is
'Modifier:修改人';

comment on column d_plan_road_info.note_msg is
'备注信息';

alter table d_plan_road_info
   add constraint PK_D_PLAN_ROAD_INFO primary key (plan_road_id);

/*==============================================================*/
/* Index: dpri_spid                                             */
/*==============================================================*/
create index dpri_spid on d_plan_road_info (
   start_poi_id ASC
);

/*==============================================================*/
/* Index: dpri_epid                                             */
/*==============================================================*/
create index dpri_epid on d_plan_road_info (
   end_poi_id ASC
);

/*==============================================================*/
/* Table: d_term_info                                           */
/*==============================================================*/
create table d_term_info (
   term_id_no           NUMBER(16)            not null,
   term_id              VARCHAR2(32)          not null,
   term_type_id         VARCHAR2(64)          not null,
   term_code            VARCHAR2(50)          not null,
   org_id               NUMBER(18)            not null,
   auth_code            VARCHAR2(100),
   data_from            VARCHAR2(64)          not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_term_info is
'终端信息表
删除时与终端绑定信息表（d_vehicle_term）联动，同步删除两个表中数据，相关删除数据移入历史表';

comment on column d_term_info.term_id_no is
'取自seq_term_id_no';

comment on column d_term_info.term_id is
'终端编号';

comment on column d_term_info.term_type_id is
'终端类型ID';

comment on column d_term_info.term_code is
'终端序列号';

comment on column d_term_info.org_id is
'单位id';

comment on column d_term_info.auth_code is
'鉴权码，系统发送的鉴权码';

comment on column d_term_info.data_from is
'数据来源取自数据字典表';

comment on column d_term_info.create_time is
'RecordTime:记录时间';

comment on column d_term_info.create_by is
'Recordor:记录人';

comment on column d_term_info.modify_time is
'ModifyTime:修改时间';

comment on column d_term_info.modify_by is
'Modifier:修改人';

alter table d_term_info
   add constraint PK_D_TERM_INFO primary key (term_id_no);

/*==============================================================*/
/* Index: D_TINFO_TYPEID                                        */
/*==============================================================*/
create index D_TINFO_TYPEID on d_term_info (
   term_type_id ASC
);

/*==============================================================*/
/* Index: d_term_tid                                            */
/*==============================================================*/
create unique index d_term_tid on d_term_info (
   term_id ASC
);

/*==============================================================*/
/* Table: d_term_info_his                                       */
/*==============================================================*/
create table d_term_info_his (
   del_term_no          VARCHAR2(36)          not null,
   term_id_no           NUMBER(16)            not null,
   term_id              VARCHAR2(32)          not null,
   term_type_id         VARCHAR2(64)          not null,
   term_code            VARCHAR2(50)          not null,
   org_id               NUMBER(18)            not null,
   auth_code            VARCHAR2(100),
   data_from            VARCHAR2(64)         default 'V'  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_term_info_his is
'终端信息历史表
';

comment on column d_term_info_his.del_term_no is
'取自UUID';

comment on column d_term_info_his.term_id_no is
'取自seq_term_id_no';

comment on column d_term_info_his.term_id is
'终端编号';

comment on column d_term_info_his.term_type_id is
'终端类型ID';

comment on column d_term_info_his.term_code is
'终端序列号';

comment on column d_term_info_his.org_id is
'单位id';

comment on column d_term_info_his.auth_code is
'鉴权码，系统发送的鉴权码';

comment on column d_term_info_his.data_from is
'数据来源：V-车辆终端 F-地区平台 E-ERP系统';

comment on column d_term_info_his.create_time is
'RecordTime:记录时间';

comment on column d_term_info_his.create_by is
'Recordor:记录人';

comment on column d_term_info_his.modify_time is
'ModifyTime:修改时间';

comment on column d_term_info_his.modify_by is
'Modifier:修改人';

comment on column d_term_info_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_term_info_his.op_by is
'操作人';

comment on column d_term_info_his.op_time is
'操作时间';

alter table d_term_info_his
   add constraint PK_D_TERM_INFO_HIS primary key (del_term_no);

/*==============================================================*/
/* Index: d_term_his_tidno                                      */
/*==============================================================*/
create index d_term_his_tidno on d_term_info_his (
   term_id_no ASC
);

/*==============================================================*/
/* Index: d_term_his_tid                                        */
/*==============================================================*/
create index d_term_his_tid on d_term_info_his (
   term_id ASC
);

/*==============================================================*/
/* Table: d_ve_alarm_switch                                     */
/*==============================================================*/
create table d_ve_alarm_switch (
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   alarm_switch         VARCHAR2(128)        default '11001111100011111000000000000101111111110011011110101111111111111111111111111111111111111111111000000000000000000000000000000000'  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_ve_alarm_switch is
'记录车辆报警开关
此表前台业务与车辆表联动，新增加车辆，插入该车辆默认报警开关数据。删除车辆，则删除此表数据，移入历史表。
每次修改此表时，需要在历史表插入修改前数据，以保证能追溯谁改的。';

comment on column d_ve_alarm_switch.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_ve_alarm_switch.alarm_switch is
'1为报警，0为不报警';

comment on column d_ve_alarm_switch.create_time is
'RecordTime:记录时间';

comment on column d_ve_alarm_switch.create_by is
'Recordor:记录人';

comment on column d_ve_alarm_switch.modify_time is
'ModifyTime:修改时间';

comment on column d_ve_alarm_switch.modify_by is
'Modifier:修改人';

alter table d_ve_alarm_switch
   add constraint PK_D_VE_ALARM_SWITCH primary key (ve_id_no);

/*==============================================================*/
/* Index: alarm_s_vid                                           */
/*==============================================================*/
create unique index alarm_s_vid on d_ve_alarm_switch (
   vehicle_id ASC
);

/*==============================================================*/
/* Table: d_ve_alarm_switch_his                                 */
/*==============================================================*/
create table d_ve_alarm_switch_his (
   del_ve_a_sw_no       VARCHAR2(36)          not null,
   ve_del_id            VARCHAR2(36),
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   alarm_switch         VARCHAR2(128)        default '11001111100011111000000000000101111111110011011110101111111111111111111111111111111111111111111000000000000000000000000000000000'  not null,
   create_time          DATE                  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note                 VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_ve_alarm_switch_his is
'记录车辆报警开关修改流水';

comment on column d_ve_alarm_switch_his.del_ve_a_sw_no is
'取自UUID';

comment on column d_ve_alarm_switch_his.ve_del_id is
'记录删除编号，取自 d_vehicle_msg_his 表中ve_del_id';

comment on column d_ve_alarm_switch_his.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_ve_alarm_switch_his.alarm_switch is
'1为报警，0为不报警';

comment on column d_ve_alarm_switch_his.create_time is
'RecordTime:记录时间';

comment on column d_ve_alarm_switch_his.create_by is
'Recordor:记录人';

comment on column d_ve_alarm_switch_his.modify_time is
'ModifyTime:修改时间';

comment on column d_ve_alarm_switch_his.modify_by is
'Modifier:修改人';

comment on column d_ve_alarm_switch_his.note is
'记录删除原因';

comment on column d_ve_alarm_switch_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_ve_alarm_switch_his.op_by is
'操作人';

comment on column d_ve_alarm_switch_his.op_time is
'操作时间';

alter table d_ve_alarm_switch_his
   add constraint PK_D_VE_ALARM_SWITCH_HIS primary key (del_ve_a_sw_no);

/*==============================================================*/
/* Index: alarm_s_his_vid                                       */
/*==============================================================*/
create index alarm_s_his_vid on d_ve_alarm_switch_his (
   vehicle_id ASC
);

/*==============================================================*/
/* Index: alarm_s_his_vidno                                     */
/*==============================================================*/
create index alarm_s_his_vidno on d_ve_alarm_switch_his (
   ve_id_no ASC
);

/*==============================================================*/
/* Table: d_ve_area_ovspeed                                     */
/*==============================================================*/
create table d_ve_area_ovspeed (
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   area_id              NUMBER(8)             not null,
   area_speed_id        NUMBER(4)            default 1  not null,
   is_photo             CHAR(1)              default '0'  not null,
   warn_speed           NUMBER(8),
   warm_duration        NUMBER(8),
   alarm_speed          NUMBER(8)             not null,
   alarm_duration2      NUMBER(8),
   begin_time           DATE                  not null,
   end_time             DATE                  not null,
   voice_times          NUMBER(4)            default 1  not null,
   voice_interval_time  NUMBER(4)            default 30,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_ve_area_ovspeed is
'记录车辆区域限速表
如删除车辆，则删除该此表数据，移入历史表。';

comment on column d_ve_area_ovspeed.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_ve_area_ovspeed.area_id is
'区域编码，取 area_id_seq';

comment on column d_ve_area_ovspeed.area_speed_id is
'1 不超过，2不低于';

comment on column d_ve_area_ovspeed.is_photo is
'1拍照，0不拍照';

comment on column d_ve_area_ovspeed.warn_speed is
'预警提示速度';

comment on column d_ve_area_ovspeed.warm_duration is
'预警速度持续时间';

comment on column d_ve_area_ovspeed.alarm_speed is
'报警速度';

comment on column d_ve_area_ovspeed.alarm_duration2 is
'报警速度持续时间';

comment on column d_ve_area_ovspeed.begin_time is
'此条记录生效时间';

comment on column d_ve_area_ovspeed.end_time is
'此条记录失效时间';

comment on column d_ve_area_ovspeed.voice_times is
'默认1次';

comment on column d_ve_area_ovspeed.voice_interval_time is
'默认30秒，单位秒';

comment on column d_ve_area_ovspeed.create_time is
'RecordTime:记录时间';

comment on column d_ve_area_ovspeed.create_by is
'Recordor:记录人';

comment on column d_ve_area_ovspeed.modify_time is
'ModifyTime:修改时间';

comment on column d_ve_area_ovspeed.modify_by is
'Modifier:修改人';

comment on column d_ve_area_ovspeed.note_msg is
'记录区域使用说明';

/*==============================================================*/
/* Index: ve_area_idnox                                         */
/*==============================================================*/
create unique index ve_area_idnox on d_ve_area_ovspeed (
   ve_id_no ASC,
   area_id ASC,
   area_speed_id ASC
);

/*==============================================================*/
/* Index: ve_area_speed_idx                                     */
/*==============================================================*/
create index ve_area_speed_idx on d_ve_area_ovspeed (
   vehicle_id ASC
);

/*==============================================================*/
/* Table: d_ve_area_ovspeed_his                                 */
/*==============================================================*/
create table d_ve_area_ovspeed_his (
   del_ve_area_spd_no   VARCHAR2(36)          not null,
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   area_id              NUMBER(8)             not null,
   area_speed_id        NUMBER(4)            default 1  not null,
   is_photo             CHAR(1)              default '0'  not null,
   warn_speed           NUMBER(8),
   warm_duration        NUMBER(8),
   alarm_speed          NUMBER(8)             not null,
   alarm_duration2      NUMBER(8),
   begin_time           DATE                  not null,
   end_time             DATE                  not null,
   voice_times          NUMBER(4)            default 1  not null,
   voice_interval_time  NUMBER(4)            default 30,
   create_time          DATE                  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   delete_by            VARCHAR2(32)          not null,
   delete_time          DATE                 default SYSDATE  not null,
   note_msg             VARCHAR2(512)
);

comment on table d_ve_area_ovspeed_his is
'记录车辆区域限速表删除历史';

comment on column d_ve_area_ovspeed_his.del_ve_area_spd_no is
'取自UUID';

comment on column d_ve_area_ovspeed_his.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_ve_area_ovspeed_his.area_id is
'区域编码，取自d_area_msg';

comment on column d_ve_area_ovspeed_his.area_speed_id is
'1 不超过，2不低于';

comment on column d_ve_area_ovspeed_his.is_photo is
'1拍照，0不拍照';

comment on column d_ve_area_ovspeed_his.warn_speed is
'预警提示速度';

comment on column d_ve_area_ovspeed_his.warm_duration is
'预警速度持续时间';

comment on column d_ve_area_ovspeed_his.alarm_speed is
'报警速度';

comment on column d_ve_area_ovspeed_his.alarm_duration2 is
'报警速度持续时间';

comment on column d_ve_area_ovspeed_his.begin_time is
'此条记录生效时间';

comment on column d_ve_area_ovspeed_his.end_time is
'此条记录失效时间';

comment on column d_ve_area_ovspeed_his.voice_times is
'默认1次';

comment on column d_ve_area_ovspeed_his.voice_interval_time is
'默认30秒，单位秒';

comment on column d_ve_area_ovspeed_his.create_time is
'RecordTime:记录时间';

comment on column d_ve_area_ovspeed_his.create_by is
'Recordor:记录人';

comment on column d_ve_area_ovspeed_his.modify_time is
'ModifyTime:修改时间';

comment on column d_ve_area_ovspeed_his.modify_by is
'Modifier:修改人';

comment on column d_ve_area_ovspeed_his.delete_by is
'删除人';

comment on column d_ve_area_ovspeed_his.delete_time is
'删除时间';

comment on column d_ve_area_ovspeed_his.note_msg is
'记录区域使用说明';

alter table d_ve_area_ovspeed_his
   add constraint PK_D_VE_AREA_OVSPEED_HIS primary key (del_ve_area_spd_no);

/*==============================================================*/
/* Index: ve_area_sphis_idx                                     */
/*==============================================================*/
create index ve_area_sphis_idx on d_ve_area_ovspeed_his (
   vehicle_id ASC
);

/*==============================================================*/
/* Index: ve_area_sphis_vidnox                                  */
/*==============================================================*/
create index ve_area_sphis_vidnox on d_ve_area_ovspeed_his (
   ve_id_no ASC
);

/*==============================================================*/
/* Table: d_ve_area_switch                                      */
/*==============================================================*/
create table d_ve_area_switch (
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   area_id              NUMBER(8)             not null,
   area_type_id         NUMBER(4)             not null,
   is_photo             CHAR(1)              default '0'  not null,
   alarm_duration       NUMBER(8)            default 1  not null,
   begin_time           DATE                  not null,
   end_time             DATE                  not null,
   voice_times          NUMBER(4)            default 1  not null,
   voice_interval_time  NUMBER(4)            default 30,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_ve_area_switch is
'记录车辆进出区域报警开关
如删除车辆，则删除此表中该车辆数据，移入历史表。';

comment on column d_ve_area_switch.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_ve_area_switch.area_id is
'区域编码，取 area_id_seq';

comment on column d_ve_area_switch.area_type_id is
'1 禁止驶入，2禁止驶出';

comment on column d_ve_area_switch.is_photo is
'1拍照，0不拍照';

comment on column d_ve_area_switch.alarm_duration is
'达到持续时间后报警，单位为秒';

comment on column d_ve_area_switch.begin_time is
'此条记录生效时间';

comment on column d_ve_area_switch.end_time is
'此条记录失效时间';

comment on column d_ve_area_switch.voice_times is
'默认1次';

comment on column d_ve_area_switch.voice_interval_time is
'默认30秒，单位秒';

comment on column d_ve_area_switch.create_time is
'RecordTime:记录时间';

comment on column d_ve_area_switch.create_by is
'Recordor:记录人';

comment on column d_ve_area_switch.modify_time is
'ModifyTime:修改时间';

comment on column d_ve_area_switch.modify_by is
'Modifier:修改人';

comment on column d_ve_area_switch.note_msg is
'记录区域使用说明';

/*==============================================================*/
/* Index: ve_area_idx                                           */
/*==============================================================*/
create unique index ve_area_idx on d_ve_area_switch (
   ve_id_no ASC,
   area_id ASC,
   area_type_id ASC
);

/*==============================================================*/
/* Index: dvas_ve_idx                                           */
/*==============================================================*/
create index dvas_ve_idx on d_ve_area_switch (
   vehicle_id ASC
);

/*==============================================================*/
/* Table: d_ve_area_switch_his                                  */
/*==============================================================*/
create table d_ve_area_switch_his (
   del_ve_area_sw_no    VARCHAR2(36)          not null,
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   area_id              NUMBER(8)             not null,
   area_type_id         NUMBER(4)             not null,
   is_photo             CHAR(1)              default '0'  not null,
   alarm_duration       NUMBER(8)            default 1  not null,
   begin_time           DATE                  not null,
   end_time             DATE                  not null,
   voice_times          NUMBER(4)            default 1  not null,
   voice_interval_time  NUMBER(4)            default 30,
   create_time          DATE                  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_ve_area_switch_his is
'记录车辆进出区域报警开关删除情况';

comment on column d_ve_area_switch_his.del_ve_area_sw_no is
'取自UUID';

comment on column d_ve_area_switch_his.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_ve_area_switch_his.area_id is
'区域编码，取 area_id_seq';

comment on column d_ve_area_switch_his.area_type_id is
'1 禁止驶入，2禁止驶出';

comment on column d_ve_area_switch_his.is_photo is
'1拍照，0不拍照';

comment on column d_ve_area_switch_his.alarm_duration is
'达到持续时间后报警，单位为秒';

comment on column d_ve_area_switch_his.begin_time is
'此条记录生效时间';

comment on column d_ve_area_switch_his.end_time is
'此条记录失效时间';

comment on column d_ve_area_switch_his.voice_times is
'默认1次';

comment on column d_ve_area_switch_his.voice_interval_time is
'默认30秒，单位秒';

comment on column d_ve_area_switch_his.create_time is
'RecordTime:记录时间';

comment on column d_ve_area_switch_his.create_by is
'Recordor:记录人';

comment on column d_ve_area_switch_his.modify_time is
'ModifyTime:修改时间';

comment on column d_ve_area_switch_his.modify_by is
'Modifier:修改人';

comment on column d_ve_area_switch_his.note_msg is
'记录区域使用说明';

comment on column d_ve_area_switch_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_ve_area_switch_his.op_by is
'操作人';

comment on column d_ve_area_switch_his.op_time is
'操作时间';

alter table d_ve_area_switch_his
   add constraint PK_D_VE_AREA_SWITCH_HIS primary key (del_ve_area_sw_no);

/*==============================================================*/
/* Index: ve_area_switch_his_idx                                */
/*==============================================================*/
create index ve_area_switch_his_idx on d_ve_area_switch_his (
   vehicle_id ASC,
   area_id ASC
);

/*==============================================================*/
/* Table: d_ve_over_speed                                       */
/*==============================================================*/
create table d_ve_over_speed (
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   warn_speed           NUMBER(8),
   warm_duration        NUMBER(8),
   alarm_speed          NUMBER(8)             not null,
   alarm_duration       NUMBER(8),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_ve_over_speed is
'记录车辆限速值
此表前台业务与车辆表联动，新增加车辆，默认插入此表数据。删除车辆，则删除此表数据，移入历史表。
每次修改此表时，需要在历史表插入修改前数据，以保证能追溯谁改的。';

comment on column d_ve_over_speed.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_ve_over_speed.warn_speed is
'预警提示速度';

comment on column d_ve_over_speed.warm_duration is
'预警速度持续时间，单位秒';

comment on column d_ve_over_speed.alarm_speed is
'报警速度';

comment on column d_ve_over_speed.alarm_duration is
'报警速度持续时间，单位秒';

comment on column d_ve_over_speed.create_time is
'RecordTime:记录时间';

comment on column d_ve_over_speed.create_by is
'Recordor:记录人';

comment on column d_ve_over_speed.modify_time is
'ModifyTime:修改时间';

comment on column d_ve_over_speed.modify_by is
'Modifier:修改人';

alter table d_ve_over_speed
   add constraint PK_D_VE_OVER_SPEED primary key (ve_id_no);

/*==============================================================*/
/* Index: d_ve_osp_veid                                         */
/*==============================================================*/
create index d_ve_osp_veid on d_ve_over_speed (
   vehicle_id ASC
);

/*==============================================================*/
/* Table: d_ve_over_speed_his                                   */
/*==============================================================*/
create table d_ve_over_speed_his (
   del_ve_speed_no      VARCHAR2(36)          not null,
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   warn_speed           NUMBER(8),
   warm_duration        NUMBER(8),
   alarm_speed          NUMBER(8)             not null,
   alarm_duration       NUMBER(8),
   create_time          DATE                  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_ve_over_speed_his is
'记录车辆限速值修改流水';

comment on column d_ve_over_speed_his.del_ve_speed_no is
'取自UUID';

comment on column d_ve_over_speed_his.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_ve_over_speed_his.warn_speed is
'预警提示速度';

comment on column d_ve_over_speed_his.warm_duration is
'预警速度持续时间，单位秒';

comment on column d_ve_over_speed_his.alarm_speed is
'报警速度';

comment on column d_ve_over_speed_his.alarm_duration is
'报警速度持续时间，单位秒';

comment on column d_ve_over_speed_his.create_time is
'RecordTime:记录时间';

comment on column d_ve_over_speed_his.create_by is
'Recordor:记录人';

comment on column d_ve_over_speed_his.modify_time is
'ModifyTime:修改时间';

comment on column d_ve_over_speed_his.modify_by is
'Modifier:修改人';

comment on column d_ve_over_speed_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_ve_over_speed_his.op_by is
'操作人';

comment on column d_ve_over_speed_his.op_time is
'操作时间';

alter table d_ve_over_speed_his
   add constraint PK_D_VE_OVER_SPEED_HIS primary key (del_ve_speed_no);

/*==============================================================*/
/* Index: dvosh_veid_no                                         */
/*==============================================================*/
create index dvosh_veid_no on d_ve_over_speed_his (
   ve_id_no ASC
);

/*==============================================================*/
/* Index: dvosh_veidx                                           */
/*==============================================================*/
create index dvosh_veidx on d_ve_over_speed_his (
   vehicle_id ASC
);

/*==============================================================*/
/* Table: d_ve_tank                                             */
/*==============================================================*/
create table d_ve_tank (
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   effective_volume     NUMBER(12,2)          not null,
   first_barn           NUMBER(12,2)          not null,
   second_barn          NUMBER(12,2),
   third_barn           NUMBER(12,2),
   fourth_barn          NUMBER(12,2),
   fifth_barn           NUMBER(12,2),
   sixth_barn           NUMBER(12,2),
   tank_count           NUMBER(5)            default 0,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_ve_tank is
'车辆罐体信息表';

comment on column d_ve_tank.ve_id_no is
'取自d_vehicle_msg中的id_no,与此表中vehicle_id一一对应';

comment on column d_ve_tank.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_ve_tank.effective_volume is
'仓总容量单位为升';

comment on column d_ve_tank.first_barn is
'仓容量，如果为空则表示没有此仓';

comment on column d_ve_tank.second_barn is
'仓容量，如果为空则表示没有此仓';

comment on column d_ve_tank.third_barn is
'仓容量，如果为空则表示没有此仓  ';

comment on column d_ve_tank.fourth_barn is
'仓容量，如果为空则表示没有此仓  ';

comment on column d_ve_tank.fifth_barn is
'仓容量，如果为空则表示没有此仓  ';

comment on column d_ve_tank.sixth_barn is
'仓容量，如果为空则表示没有此仓        ';

comment on column d_ve_tank.tank_count is
'仓总数量';

comment on column d_ve_tank.create_time is
'RecordTime:记录时间';

comment on column d_ve_tank.create_by is
'Recordor:记录人';

comment on column d_ve_tank.modify_time is
'ModifyTime:修改时间';

comment on column d_ve_tank.modify_by is
'Modifier:修改人';

alter table d_ve_tank
   add constraint PK_D_VE_TANK primary key (ve_id_no);

/*==============================================================*/
/* Table: d_ve_tank_his                                         */
/*==============================================================*/
create table d_ve_tank_his (
   del_id_no            VARCHAR2(36)          not null,
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   effective_volume     NUMBER(12,2)          not null,
   first_barn           NUMBER(12,2)          not null,
   second_barn          NUMBER(12,2),
   third_barn           NUMBER(12,2),
   fourth_barn          NUMBER(12,2),
   fifth_barn           NUMBER(12,2),
   sixth_barn           NUMBER(12,2),
   tank_count           NUMBER(5)            default 0,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_ve_tank_his is
'车辆罐体历史信息表';

comment on column d_ve_tank_his.del_id_no is
'删除流水取自UUID';

comment on column d_ve_tank_his.ve_id_no is
'取自d_vehicle_msg中的id_no,与此表中vehicle_id一一对应';

comment on column d_ve_tank_his.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_ve_tank_his.effective_volume is
'仓总容量单位为升';

comment on column d_ve_tank_his.first_barn is
'仓容量，如果为空则表示没有此仓';

comment on column d_ve_tank_his.second_barn is
'仓容量，如果为空则表示没有此仓';

comment on column d_ve_tank_his.third_barn is
'仓容量，如果为空则表示没有此仓  ';

comment on column d_ve_tank_his.fourth_barn is
'仓容量，如果为空则表示没有此仓  ';

comment on column d_ve_tank_his.fifth_barn is
'仓容量，如果为空则表示没有此仓  ';

comment on column d_ve_tank_his.sixth_barn is
'仓容量，如果为空则表示没有此仓        ';

comment on column d_ve_tank_his.tank_count is
'仓总数量';

comment on column d_ve_tank_his.create_time is
'RecordTime:记录时间';

comment on column d_ve_tank_his.create_by is
'Recordor:记录人';

comment on column d_ve_tank_his.modify_time is
'ModifyTime:修改时间';

comment on column d_ve_tank_his.modify_by is
'Modifier:修改人';

comment on column d_ve_tank_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_ve_tank_his.op_by is
'操作人';

comment on column d_ve_tank_his.op_time is
'操作时间';

alter table d_ve_tank_his
   add constraint PK_D_VE_TANK_HIS primary key (del_id_no);

/*==============================================================*/
/* Table: d_vehicle_camera                                      */
/*==============================================================*/
create table d_vehicle_camera (
   cam_id               NUMBER(12)            not null,
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   term_id              VARCHAR2(32)          not null,
   camera_no            NUMBER(8)             not null,
   camera_pos           NUMBER(4)             not null,
   camera_id            VARCHAR2(64),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_vehicle_camera is
'记录车辆安装的摄像头信息';

comment on column d_vehicle_camera.cam_id is
'流水号，取自seq_ve_camera_id';

comment on column d_vehicle_camera.ve_id_no is
'd_vehicle_msg中的id_no';

comment on column d_vehicle_camera.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_vehicle_camera.term_id is
'终端编号';

comment on column d_vehicle_camera.camera_no is
'本车本终端摄像头编号';

comment on column d_vehicle_camera.camera_pos is
'记录摄像头安装的位置';

comment on column d_vehicle_camera.camera_id is
'摄像头自身的设备编码';

comment on column d_vehicle_camera.create_time is
'数据创建时间';

comment on column d_vehicle_camera.create_by is
'数据创建人';

comment on column d_vehicle_camera.modify_time is
'数据修改时间';

comment on column d_vehicle_camera.modify_by is
'数据修改人';

comment on column d_vehicle_camera.note_msg is
'备注消息';

alter table d_vehicle_camera
   add constraint PK_D_VEHICLE_CAMERA primary key (cam_id);

/*==============================================================*/
/* Index: ve_camera_veid                                        */
/*==============================================================*/
create index ve_camera_veid on d_vehicle_camera (
   vehicle_id ASC
);

/*==============================================================*/
/* Table: d_vehicle_camera_his                                  */
/*==============================================================*/
create table d_vehicle_camera_his (
   del_ve_camera_no     VARCHAR2(36)          not null,
   ve_del_id            VARCHAR2(36),
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   term_id              VARCHAR2(32)          not null,
   camera_no            NUMBER(8)             not null,
   camera_pos           NUMBER(4)             not null,
   camera_id            VARCHAR2(64),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   delete_by            VARCHAR2(32)          not null,
   delete_time          DATE                 default SYSDATE  not null,
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_vehicle_camera_his is
'记录车辆安装的摄像头信息历史信息';

comment on column d_vehicle_camera_his.del_ve_camera_no is
'取自UUID';

comment on column d_vehicle_camera_his.ve_del_id is
'记录删除编号，取自 d_vehicle_msg_his表中ve_del_id';

comment on column d_vehicle_camera_his.ve_id_no is
'd_vehicle_msg中的id_no';

comment on column d_vehicle_camera_his.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column d_vehicle_camera_his.term_id is
'终端编号';

comment on column d_vehicle_camera_his.camera_no is
'本车本终端摄像头编号';

comment on column d_vehicle_camera_his.camera_pos is
'记录摄像头安装的位置';

comment on column d_vehicle_camera_his.camera_id is
'摄像头自身的设备编码';

comment on column d_vehicle_camera_his.create_time is
'数据创建时间';

comment on column d_vehicle_camera_his.create_by is
'数据创建人';

comment on column d_vehicle_camera_his.modify_time is
'数据修改时间';

comment on column d_vehicle_camera_his.modify_by is
'数据修改人';

comment on column d_vehicle_camera_his.delete_by is
'删除人';

comment on column d_vehicle_camera_his.delete_time is
'删除时间';

comment on column d_vehicle_camera_his.note_msg is
'备注消息';

comment on column d_vehicle_camera_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_vehicle_camera_his.op_by is
'操作人';

comment on column d_vehicle_camera_his.op_time is
'操作时间';

alter table d_vehicle_camera_his
   add constraint PK_D_VEHICLE_CAMERA_HIS primary key (del_ve_camera_no);

/*==============================================================*/
/* Index: dvch_veid_no                                          */
/*==============================================================*/
create index dvch_veid_no on d_vehicle_camera_his (
   ve_id_no ASC
);

/*==============================================================*/
/* Index: dvch_ve_id                                            */
/*==============================================================*/
create index dvch_ve_id on d_vehicle_camera_his (
   vehicle_id ASC
);

/*==============================================================*/
/* Index: dvch_ved_id                                           */
/*==============================================================*/
create index dvch_ved_id on d_vehicle_camera_his (
   ve_del_id ASC
);

/*==============================================================*/
/* Table: d_vehicle_lis                                         */
/*==============================================================*/
create table d_vehicle_lis (
   ve_lis_no            NUMBER(12)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   lis_plate            VARCHAR2(24)          not null,
   lis_color            VARCHAR2(64)          not null,
   ve_type_name         VARCHAR2(128),
   engine_number        VARCHAR2(32),
   issue_date           VARCHAR2(16),
   ve_model             VARCHAR2(128),
   ve_owner             VARCHAR2(128),
   reg_date             VARCHAR2(16),
   use_nature           VARCHAR2(32),
   vin_code             VARCHAR2(32),
   issue_org            VARCHAR2(128),
   reg_address          VARCHAR2(256),
   inspection_rec       VARCHAR2(256),
   passenger_capacity   VARCHAR2(16),
   total_weight         VARCHAR2(64),
   curb_weight          VARCHAR2(64),
   permitted_weight     VARCHAR2(64),
   overall_dimension    VARCHAR2(32),
   traction_weight      VARCHAR2(64),
   energy_sign          VARCHAR2(32),
   record_number        VARCHAR2(32),
   barcode_number       VARCHAR2(32),
   oper_lis_start_date  VARCHAR2(16),
   oper_lis_end_date    VARCHAR2(16),
   ve_lis_front_addr    VARCHAR2(256),
   ve_lis_back_addr     VARCHAR2(256),
   ocr_raw_json         CLOB,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_vehicle_lis is
'记录车辆行驶证信息，支持OCR识别';

comment on column d_vehicle_lis.ve_lis_no is
'流水号，取自seq_dvl_no';

comment on column d_vehicle_lis.vehicle_id is
'由车牌颜色+车牌号组成';

comment on column d_vehicle_lis.lis_plate is
'车牌号';

comment on column d_vehicle_lis.lis_color is
'车牌颜色';

comment on column d_vehicle_lis.ve_type_name is
'车辆类型名称';

comment on column d_vehicle_lis.engine_number is
'发动机号码';

comment on column d_vehicle_lis.issue_date is
'发证日期';

comment on column d_vehicle_lis.ve_model is
'品牌型号';

comment on column d_vehicle_lis.ve_owner is
'所有人';

comment on column d_vehicle_lis.reg_date is
'注册日期';

comment on column d_vehicle_lis.use_nature is
'使用性质';

comment on column d_vehicle_lis.vin_code is
'车辆识别代码';

comment on column d_vehicle_lis.issue_org is
'签发机关';

comment on column d_vehicle_lis.reg_address is
'注册地址';

comment on column d_vehicle_lis.inspection_rec is
'检验记录';

comment on column d_vehicle_lis.passenger_capacity is
'核定载人数';

comment on column d_vehicle_lis.total_weight is
'总质量';

comment on column d_vehicle_lis.curb_weight is
'整备质量';

comment on column d_vehicle_lis.permitted_weight is
'核定载质量';

comment on column d_vehicle_lis.overall_dimension is
'外廓尺寸';

comment on column d_vehicle_lis.traction_weight is
'准牵引总质量';

comment on column d_vehicle_lis.energy_sign is
'能源标志';

comment on column d_vehicle_lis.record_number is
'档案编号';

comment on column d_vehicle_lis.barcode_number is
'条形码编号';

comment on column d_vehicle_lis.oper_lis_start_date is
'营运证有效期开始';

comment on column d_vehicle_lis.oper_lis_end_date is
'营运证有效期结束';

comment on column d_vehicle_lis.ve_lis_front_addr is
'行驶证正面图片地址';

comment on column d_vehicle_lis.ve_lis_back_addr is
'行驶证背面图片地址';

comment on column d_vehicle_lis.ocr_raw_json is
'OCR原始返回完整JSON（用于核对、溯源识别结果，非常关键）';

comment on column d_vehicle_lis.create_time is
'数据创建时间';

comment on column d_vehicle_lis.create_by is
'数据创建人';

comment on column d_vehicle_lis.modify_time is
'数据修改时间';

comment on column d_vehicle_lis.modify_by is
'数据修改人';

comment on column d_vehicle_lis.note_msg is
'备注消息';

alter table d_vehicle_lis
   add constraint PK_D_VEHICLE_LIS primary key (ve_lis_no);

/*==============================================================*/
/* Index: dvl_ve_id                                             */
/*==============================================================*/
create index dvl_ve_id on d_vehicle_lis (
   vehicle_id ASC
);

/*==============================================================*/
/* Index: dvl_ve_lis                                            */
/*==============================================================*/
create index dvl_ve_lis on d_vehicle_lis (
   lis_plate ASC
);

/*==============================================================*/
/* Table: d_vehicle_lis_his                                     */
/*==============================================================*/
create table d_vehicle_lis_his (
   ve_lis_no            NUMBER(12)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   lis_plate            VARCHAR2(24)          not null,
   lis_color            VARCHAR2(64)          not null,
   ve_type_name         VARCHAR2(128),
   engine_number        VARCHAR2(32),
   issue_date           VARCHAR2(16),
   ve_model             VARCHAR2(128),
   ve_owner             VARCHAR2(128),
   reg_date             VARCHAR2(16),
   use_nature           VARCHAR2(32),
   vin_code             VARCHAR2(32),
   issue_org            VARCHAR2(128),
   reg_address          VARCHAR2(256),
   inspection_rec       VARCHAR2(256),
   passenger_capacity   VARCHAR2(16),
   total_weight         VARCHAR2(64),
   curb_weight          VARCHAR2(64),
   permitted_weight     VARCHAR2(64),
   overall_dimension    VARCHAR2(32),
   traction_weight      VARCHAR2(64),
   energy_sign          VARCHAR2(32),
   record_number        VARCHAR2(32),
   barcode_number       VARCHAR2(32),
   oper_lis_start_date  VARCHAR2(16),
   oper_lis_end_date    VARCHAR2(16),
   ve_lis_front_addr    VARCHAR2(256),
   ve_lis_back_addr     VARCHAR2(256),
   ocr_raw_json         CLOB,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_vehicle_lis_his is
'记录车辆行驶证历史信息，支持OCR识别';

comment on column d_vehicle_lis_his.ve_lis_no is
'流水号，取自seq_dvl_no';

comment on column d_vehicle_lis_his.vehicle_id is
'由车牌颜色+车牌号组成';

comment on column d_vehicle_lis_his.lis_plate is
'车牌号';

comment on column d_vehicle_lis_his.lis_color is
'车牌颜色';

comment on column d_vehicle_lis_his.ve_type_name is
'车辆类型名称';

comment on column d_vehicle_lis_his.engine_number is
'发动机号码';

comment on column d_vehicle_lis_his.issue_date is
'发证日期';

comment on column d_vehicle_lis_his.ve_model is
'品牌型号';

comment on column d_vehicle_lis_his.ve_owner is
'所有人';

comment on column d_vehicle_lis_his.reg_date is
'注册日期';

comment on column d_vehicle_lis_his.use_nature is
'使用性质';

comment on column d_vehicle_lis_his.vin_code is
'车辆识别代码';

comment on column d_vehicle_lis_his.issue_org is
'签发机关';

comment on column d_vehicle_lis_his.reg_address is
'注册地址';

comment on column d_vehicle_lis_his.inspection_rec is
'检验记录';

comment on column d_vehicle_lis_his.passenger_capacity is
'核定载人数';

comment on column d_vehicle_lis_his.total_weight is
'总质量';

comment on column d_vehicle_lis_his.curb_weight is
'整备质量';

comment on column d_vehicle_lis_his.permitted_weight is
'核定载质量';

comment on column d_vehicle_lis_his.overall_dimension is
'外廓尺寸';

comment on column d_vehicle_lis_his.traction_weight is
'准牵引总质量';

comment on column d_vehicle_lis_his.energy_sign is
'能源标志';

comment on column d_vehicle_lis_his.record_number is
'档案编号';

comment on column d_vehicle_lis_his.barcode_number is
'条形码编号';

comment on column d_vehicle_lis_his.oper_lis_start_date is
'营运证有效期开始';

comment on column d_vehicle_lis_his.oper_lis_end_date is
'营运证有效期结束';

comment on column d_vehicle_lis_his.ve_lis_front_addr is
'行驶证正面图片地址';

comment on column d_vehicle_lis_his.ve_lis_back_addr is
'行驶证背面图片地址';

comment on column d_vehicle_lis_his.ocr_raw_json is
'OCR原始返回完整JSON（用于核对、溯源识别结果，非常关键）';

comment on column d_vehicle_lis_his.create_time is
'数据创建时间';

comment on column d_vehicle_lis_his.create_by is
'数据创建人';

comment on column d_vehicle_lis_his.modify_time is
'数据修改时间';

comment on column d_vehicle_lis_his.modify_by is
'数据修改人';

comment on column d_vehicle_lis_his.note_msg is
'备注消息';

comment on column d_vehicle_lis_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_vehicle_lis_his.op_by is
'操作人';

comment on column d_vehicle_lis_his.op_time is
'操作时间';

/*==============================================================*/
/* Index: dvlh_ve_id                                            */
/*==============================================================*/
create index dvlh_ve_id on d_vehicle_lis_his (
   vehicle_id ASC
);

/*==============================================================*/
/* Index: dvlh_ve_lis                                           */
/*==============================================================*/
create index dvlh_ve_lis on d_vehicle_lis_his (
   lis_plate ASC
);

/*==============================================================*/
/* Index: dvlh_ve_lis_no                                        */
/*==============================================================*/
create index dvlh_ve_lis_no on d_vehicle_lis_his (
   ve_lis_no ASC
);

/*==============================================================*/
/* Table: d_vehicle_msg                                         */
/*==============================================================*/
create table d_vehicle_msg (
   id_no                NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   lis_plate            VARCHAR2(24)          not null,
   lis_color            VARCHAR2(64)          not null,
   org_id               NUMBER(18),
   m_driverid           VARCHAR2(32),
   s_driverid           VARCHAR2(32),
   sup_empid            VARCHAR2(32),
   vehicle_type_id      VARCHAR2(64)          not null,
   vehicle_use          VARCHAR2(64)          not null,
   scrapped_flag        NUMBER(1)            default 0  not null,
   user_dcode           VARCHAR2(32),
   data_from            VARCHAR2(64),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_vehicle_msg is
'记录车辆基本信息';

comment on column d_vehicle_msg.id_no is
'主键ID，为了查询删除方便';

comment on column d_vehicle_msg.vehicle_id is
'由车牌颜色+车牌号组成';

comment on column d_vehicle_msg.lis_plate is
'车牌号';

comment on column d_vehicle_msg.lis_color is
'车牌颜色';

comment on column d_vehicle_msg.org_id is
'车辆归属的组织机构';

comment on column d_vehicle_msg.m_driverid is
'驾驶员employee_id';

comment on column d_vehicle_msg.s_driverid is
'副驾驶employee_id';

comment on column d_vehicle_msg.sup_empid is
'押运员employee_id';

comment on column d_vehicle_msg.vehicle_type_id is
'车辆类型';

comment on column d_vehicle_msg.vehicle_use is
'车辆用途，字典项';

comment on column d_vehicle_msg.scrapped_flag is
'是否报废';

comment on column d_vehicle_msg.user_dcode is
'用户自定义编号';

comment on column d_vehicle_msg.data_from is
'数据来源取自数据字典';

comment on column d_vehicle_msg.create_time is
'数据创建时间';

comment on column d_vehicle_msg.create_by is
'数据创建人';

comment on column d_vehicle_msg.modify_time is
'数据修改时间';

comment on column d_vehicle_msg.modify_by is
'数据修改人';

comment on column d_vehicle_msg.note_msg is
'备注消息';

alter table d_vehicle_msg
   add constraint PK_D_VEHICLE_MSG primary key (id_no);

/*==============================================================*/
/* Index: vehicle_idx                                           */
/*==============================================================*/
create unique index vehicle_idx on d_vehicle_msg (
   lis_plate ASC,
   lis_color ASC
);

/*==============================================================*/
/* Table: d_vehicle_msg_his                                     */
/*==============================================================*/
create table d_vehicle_msg_his (
   del_id_no            VARCHAR2(36)          not null,
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   lis_plate            VARCHAR2(24)          not null,
   lis_color            VARCHAR2(64)          not null,
   org_id               NUMBER(18)            not null,
   m_driverid           VARCHAR2(32),
   s_driverid           VARCHAR2(32),
   sup_empid            VARCHAR2(32),
   vehicle_type_id      VARCHAR2(64)          not null,
   vehicle_use          VARCHAR2(64)          not null,
   scrapped_flag        NUMBER(1)            default 0  not null,
   user_dcode           VARCHAR2(32),
   data_from            VARCHAR2(64),
   delete_flag          NUMBER(1)             not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_vehicle_msg_his is
'记录删除的车辆基本信息';

comment on column d_vehicle_msg_his.del_id_no is
' 流水号，取自UUID';

comment on column d_vehicle_msg_his.ve_id_no is
'车辆IDNO';

comment on column d_vehicle_msg_his.vehicle_id is
'由车牌颜色+车牌号组成';

comment on column d_vehicle_msg_his.lis_plate is
'车牌号';

comment on column d_vehicle_msg_his.lis_color is
'车牌颜色';

comment on column d_vehicle_msg_his.org_id is
'车辆归属的组织机构';

comment on column d_vehicle_msg_his.m_driverid is
'驾驶员employee_id';

comment on column d_vehicle_msg_his.s_driverid is
'副驾驶employee_id';

comment on column d_vehicle_msg_his.sup_empid is
'押运员employee_id';

comment on column d_vehicle_msg_his.vehicle_type_id is
'车辆类型';

comment on column d_vehicle_msg_his.vehicle_use is
'车辆用途，字典项';

comment on column d_vehicle_msg_his.scrapped_flag is
'是否报废';

comment on column d_vehicle_msg_his.user_dcode is
'用户自定义编号';

comment on column d_vehicle_msg_his.data_from is
'数据来源取自数据字典：V-车辆终端；
F-地区平台';

comment on column d_vehicle_msg_his.delete_flag is
'删除标志，0 正常，1 删除';

comment on column d_vehicle_msg_his.create_time is
'数据创建时间';

comment on column d_vehicle_msg_his.create_by is
'数据创建人';

comment on column d_vehicle_msg_his.modify_time is
'数据修改时间';

comment on column d_vehicle_msg_his.modify_by is
'数据修改人';

comment on column d_vehicle_msg_his.note_msg is
'备注消息';

comment on column d_vehicle_msg_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_vehicle_msg_his.op_by is
'操作人';

comment on column d_vehicle_msg_his.op_time is
'操作时间';

alter table d_vehicle_msg_his
   add constraint PK_D_VEHICLE_MSG_HIS primary key (del_id_no);

/*==============================================================*/
/* Index: dvmh_idx                                              */
/*==============================================================*/
create index dvmh_idx on d_vehicle_msg_his (
   lis_plate ASC,
   lis_color ASC
);

/*==============================================================*/
/* Index: dvmh_idnox                                            */
/*==============================================================*/
create index dvmh_idnox on d_vehicle_msg_his (
   ve_id_no ASC
);

/*==============================================================*/
/* Table: d_vehicle_term                                        */
/*==============================================================*/
create table d_vehicle_term (
   bind_id_no           NUMBER(16)            not null,
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   term_id              VARCHAR2(32)          not null,
   sim_id               VARCHAR2(16)          not null,
   upd_time             NUMBER(6)            default 30  not null,
   m_ip                 VARCHAR2(32),
   m_port               NUMBER(6),
   s_ip                 VARCHAR2(32),
   s_port               NUMBER(6),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   bind_start_time      DATE,
   bind_end_time        DATE
);

comment on table d_vehicle_term is
'记录车辆和终端及SIM卡绑定信息,如果删除，先将数据挪入历史表，再删除本表数据';

comment on column d_vehicle_term.bind_id_no is
'取自seq_ve_bind_no';

comment on column d_vehicle_term.ve_id_no is
'取自d_vehicle_msg中的id_no,与此表中vehicle_id一一对应';

comment on column d_vehicle_term.vehicle_id is
'车辆ID，车牌号+颜色';

comment on column d_vehicle_term.term_id is
'终端编号';

comment on column d_vehicle_term.sim_id is
'终端使用的SIM卡信息';

comment on column d_vehicle_term.upd_time is
'记录终端回传间隔';

comment on column d_vehicle_term.m_ip is
'主ip';

comment on column d_vehicle_term.m_port is
'主port';

comment on column d_vehicle_term.s_ip is
'从ip';

comment on column d_vehicle_term.s_port is
'从port';

comment on column d_vehicle_term.create_time is
'RecordTime:记录时间';

comment on column d_vehicle_term.create_by is
'Recordor:记录人';

comment on column d_vehicle_term.modify_time is
'ModifyTime:修改时间';

comment on column d_vehicle_term.modify_by is
'Modifier:修改人';

comment on column d_vehicle_term.bind_start_time is
'临时入厂业务，绑定时间';

comment on column d_vehicle_term.bind_end_time is
'临时入厂业务，解绑时间';

alter table d_vehicle_term
   add constraint PK_D_VEHICLE_TERM primary key (bind_id_no);

/*==============================================================*/
/* Index: ve_term_veidx                                         */
/*==============================================================*/
create unique index ve_term_veidx on d_vehicle_term (
   vehicle_id ASC
);

/*==============================================================*/
/* Index: ve_term_trmidx                                        */
/*==============================================================*/
create unique index ve_term_trmidx on d_vehicle_term (
   term_id ASC
);

/*==============================================================*/
/* Index: ve_term_simidx                                        */
/*==============================================================*/
create unique index ve_term_simidx on d_vehicle_term (
   sim_id ASC
);

/*==============================================================*/
/* Index: ve_term_veidno                                        */
/*==============================================================*/
create index ve_term_veidno on d_vehicle_term (
   ve_id_no ASC
);

/*==============================================================*/
/* Table: d_vehicle_term_dy                                     */
/*==============================================================*/
create table d_vehicle_term_dy (
   bind_id_no           NUMBER(16)            not null,
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   term_id              VARCHAR2(32)          not null,
   sim_id               VARCHAR2(16)          not null,
   bind_start_time      DATE,
   bind_end_time        DATE,
   upd_time             NUMBER(6)            default 30  not null,
   m_ip                 VARCHAR2(32),
   m_port               NUMBER(6),
   s_ip                 VARCHAR2(32),
   s_port               NUMBER(6),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table d_vehicle_term_dy is
'临时入厂安装临时终端业务，车辆终端sim卡绑定表';

comment on column d_vehicle_term_dy.bind_id_no is
'取自seq_ve_bind_no';

comment on column d_vehicle_term_dy.ve_id_no is
'取自d_vehicle_msg中的id_no,与此表中vehicle_id一一对应';

comment on column d_vehicle_term_dy.vehicle_id is
'车辆ID，车牌号+颜色';

comment on column d_vehicle_term_dy.term_id is
'终端编号';

comment on column d_vehicle_term_dy.sim_id is
'终端使用的SIM卡信息';

comment on column d_vehicle_term_dy.bind_start_time is
'临时入厂业务，绑定时间';

comment on column d_vehicle_term_dy.bind_end_time is
'临时入厂业务，解绑时间';

comment on column d_vehicle_term_dy.upd_time is
'记录终端回传间隔';

comment on column d_vehicle_term_dy.m_ip is
'主ip';

comment on column d_vehicle_term_dy.m_port is
'主port';

comment on column d_vehicle_term_dy.s_ip is
'从ip';

comment on column d_vehicle_term_dy.s_port is
'从port';

comment on column d_vehicle_term_dy.create_time is
'RecordTime:记录时间';

comment on column d_vehicle_term_dy.create_by is
'Recordor:记录人';

comment on column d_vehicle_term_dy.modify_time is
'ModifyTime:修改时间';

comment on column d_vehicle_term_dy.modify_by is
'Modifier:修改人';

alter table d_vehicle_term_dy
   add constraint PK_D_VEHICLE_TERM_DY primary key (bind_id_no);

/*==============================================================*/
/* Index: dvt_dy_veidno                                         */
/*==============================================================*/
create index dvt_dy_veidno on d_vehicle_term_dy (
   ve_id_no ASC
);

/*==============================================================*/
/* Index: dvt_dy_veid                                           */
/*==============================================================*/
create index dvt_dy_veid on d_vehicle_term_dy (
   vehicle_id ASC
);

/*==============================================================*/
/* Index: dvt_dy_tid                                            */
/*==============================================================*/
create index dvt_dy_tid on d_vehicle_term_dy (
   term_id ASC
);

/*==============================================================*/
/* Index: dvt_dy_sid                                            */
/*==============================================================*/
create index dvt_dy_sid on d_vehicle_term_dy (
   sim_id ASC
);

/*==============================================================*/
/* Table: d_vehicle_term_his                                    */
/*==============================================================*/
create table d_vehicle_term_his (
   ve_term_del_id       VARCHAR2(36)          not null,
   ve_del_id            VARCHAR2(36),
   del_term_no          VARCHAR2(36),
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   term_id              VARCHAR2(32)          not null,
   sim_id               VARCHAR2(16)          not null,
   upd_time             NUMBER(6)            default 30  not null,
   m_ip                 VARCHAR2(32),
   m_port               NUMBER(6),
   s_ip                 VARCHAR2(32),
   s_port               NUMBER(6),
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table d_vehicle_term_his is
'记录车辆和终端及SIM卡绑定信息历史表,删除车辆或终端时，同步删除此表数据，移入历史表';

comment on column d_vehicle_term_his.ve_term_del_id is
'取自UUID';

comment on column d_vehicle_term_his.ve_del_id is
'记录删除编号，取自 del_vehicle_seq';

comment on column d_vehicle_term_his.del_term_no is
'删除终端流水号,取自d_term_info_his表中del_term_no列';

comment on column d_vehicle_term_his.ve_id_no is
'd_vehicle_term表中ve_id_no';

comment on column d_vehicle_term_his.vehicle_id is
'车辆ID，车牌号+颜色';

comment on column d_vehicle_term_his.term_id is
'终端编号';

comment on column d_vehicle_term_his.sim_id is
'终端使用的SIM卡信息';

comment on column d_vehicle_term_his.upd_time is
'记录终端回传间隔';

comment on column d_vehicle_term_his.m_ip is
'主ip';

comment on column d_vehicle_term_his.m_port is
'主port';

comment on column d_vehicle_term_his.s_ip is
'从ip';

comment on column d_vehicle_term_his.s_port is
'从port';

comment on column d_vehicle_term_his.create_time is
'RecordTime:记录时间';

comment on column d_vehicle_term_his.create_by is
'Recordor:记录人';

comment on column d_vehicle_term_his.modify_time is
'ModifyTime:修改时间';

comment on column d_vehicle_term_his.modify_by is
'Modifier:修改人';

comment on column d_vehicle_term_his.op_type is
'操作类型,1 删除，2更新';

comment on column d_vehicle_term_his.op_by is
'操作人';

comment on column d_vehicle_term_his.op_time is
'操作时间';

alter table d_vehicle_term_his
   add constraint PK_D_VEHICLE_TERM_HIS primary key (ve_term_del_id);

/*==============================================================*/
/* Index: ve_term_his_veidnox                                   */
/*==============================================================*/
create index ve_term_his_veidnox on d_vehicle_term_his (
   ve_id_no ASC
);

/*==============================================================*/
/* Index: ve_term_his_trmidx                                    */
/*==============================================================*/
create index ve_term_his_trmidx on d_vehicle_term_his (
   term_id ASC
);

/*==============================================================*/
/* Index: ve_term_his_simidx                                    */
/*==============================================================*/
create index ve_term_his_simidx on d_vehicle_term_his (
   sim_id ASC
);

/*==============================================================*/
/* Index: ve_term_his_veidx                                     */
/*==============================================================*/
create index ve_term_his_veidx on d_vehicle_term_his (
   vehicle_id ASC
);

/*==============================================================*/
/* Table: s_alarm_code                                          */
/*==============================================================*/
create table s_alarm_code (
   alarm_no             NUMBER(4)             not null,
   alarm_code           VARCHAR2(64)          not null,
   alarm_name           VARCHAR2(128)         not null,
   byte_idx             NUMBER(2)             not null,
   bit_idx              NUMBER(2)             not null,
   mask_hex             VARCHAR2(8)           not null,
   alarm_source         VARCHAR2(32)          not null,
   status               VARCHAR2(16)          not null,
   default_switch       NUMBER(1)             not null,
   sort_no              NUMBER(4)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_alarm_code is
'所有报警位定义全部入库，前端复选框从这张表加载渲染，不能写死前端';

comment on column s_alarm_code.alarm_no is
'报警编号0‑127,也是在报警字符串中的位置';

comment on column s_alarm_code.alarm_code is
'英文编码 OVER_SPEED';

comment on column s_alarm_code.alarm_name is
'报警中文名称';

comment on column s_alarm_code.byte_idx is
'所属字节 0‑15';

comment on column s_alarm_code.bit_idx is
'字节内bit位 0‑7';

comment on column s_alarm_code.mask_hex is
'掩码0X80、0X40';

comment on column s_alarm_code.alarm_source is
'终端报警/平台报警/主动安全设备报警';

comment on column s_alarm_code.status is
'ENABLE可用 / DISABLE已废弃，位号永不删除';

comment on column s_alarm_code.default_switch is
'默认是否勾选 1勾选0不勾选';

comment on column s_alarm_code.sort_no is
'排序号';

comment on column s_alarm_code.create_time is
'RecordTime:记录时间';

comment on column s_alarm_code.create_by is
'Recordor:记录人';

comment on column s_alarm_code.modify_time is
'ModifyTime:修改时间';

comment on column s_alarm_code.modify_by is
'Modifier:修改人';

alter table s_alarm_code
   add constraint PK_S_ALARM_CODE primary key (alarm_no);

/*==============================================================*/
/* Table: s_data_permission                                     */
/*==============================================================*/
create table s_data_permission (
   id_no                VARCHAR2(36)          not null,
   role_id              VARCHAR2(36)          not null,
   data_type            VARCHAR2(64)          not null,
   data_id              VARCHAR2(36)          not null,
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_data_permission is
'数据权限配置表';

comment on column s_data_permission.id_no is
'数据权限流水';

comment on column s_data_permission.role_id is
'取自s_role_info';

comment on column s_data_permission.data_type is
'数据类型';

comment on column s_data_permission.data_id is
'数据ID';

comment on column s_data_permission.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_data_permission.create_time is
'数据创建时间';

comment on column s_data_permission.create_by is
'数据创建人';

comment on column s_data_permission.modify_time is
'数据修改时间';

comment on column s_data_permission.modify_by is
'数据修改人';

comment on column s_data_permission.note_msg is
'备注消息';

alter table s_data_permission
   add constraint PK_S_DATA_PERMISSION primary key (id_no);

/*==============================================================*/
/* Index: sdp_rolex                                             */
/*==============================================================*/
create index sdp_rolex on s_data_permission (
   role_id ASC
);

/*==============================================================*/
/* Table: s_dict                                                */
/*==============================================================*/
create table s_dict (
   id_no                NUMBER(8)             not null,
   dict_type            VARCHAR2(64)          not null,
   dict_code            VARCHAR2(64)          not null,
   dict_label           VARCHAR2(128)         not null,
   dict_sort            NUMBER(8)            default 0,
   parent_id            NUMBER(8)            default 0  not null,
   is_default           NUMBER(2)            default 0,
   is_status            NUMBER(2)            default 1,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   ext_json             CLOB
);

comment on table s_dict is
'一张表承载全部字典项，用 dict_type 区分字典大类，不用每类字典单独建表；支持树形字典（如组织机构）和平铺字典（如车辆状态、危化品类型）；兼容国密审计、操作日志需求。';

comment on column s_dict.id_no is
'主键ID_NO,取自seq_dict_id';

comment on column s_dict.dict_type is
'字典类型编码，例如：vehicle_state、danger_level、sex、unit_type';

comment on column s_dict.dict_code is
'字典项编码（业务唯一，用于代码判断）';

comment on column s_dict.dict_label is
'字典显示名称（前端展示文字）';

comment on column s_dict.dict_sort is
'排序号，越小越靠前';

comment on column s_dict.parent_id is
'父级 ID，0 = 一级节点，用来做树形字典（组织机构、分类层级）';

comment on column s_dict.is_default is
'是否默认项：0 否 1 是';

comment on column s_dict.is_status is
'状态：0 禁用，1 启用';

comment on column s_dict.create_time is
'数据创建时间';

comment on column s_dict.create_by is
'数据创建人';

comment on column s_dict.modify_time is
'数据修改时间';

comment on column s_dict.modify_by is
'数据修改人';

comment on column s_dict.note_msg is
'备注消息';

comment on column s_dict.ext_json is
'扩展 JSON 字段，存附加属性（颜色、图标、额外参数，例如告警颜色、图标名称）';

alter table s_dict
   add constraint PK_S_DICT primary key (id_no);

/*==============================================================*/
/* Index: sd_tcd                                                */
/*==============================================================*/
create unique index sd_tcd on s_dict (
   dict_type ASC,
   dict_code ASC
);

/*==============================================================*/
/* Index: sd_parid                                              */
/*==============================================================*/
create index sd_parid on s_dict (
   parent_id ASC
);

/*==============================================================*/
/* Table: s_dict_his                                            */
/*==============================================================*/
create table s_dict_his (
   id_no                NUMBER(8)             not null,
   dict_type            VARCHAR2(64)          not null,
   dict_code            VARCHAR2(64)          not null,
   dict_label           VARCHAR2(128)         not null,
   dict_sort            NUMBER(8)            default 0,
   parent_id            NUMBER(8)            default 0  not null,
   is_default           NUMBER(2)            default 0,
   is_status            NUMBER(2)            default 1,
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   ext_json             CLOB,
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table s_dict_his is
'数据字典历史表，所有更新删除都要插入到表中';

comment on column s_dict_his.id_no is
'主键ID_NO';

comment on column s_dict_his.dict_type is
'字典类型编码，例如：vehicle_state、danger_level、sex、unit_type';

comment on column s_dict_his.dict_code is
'字典项编码（业务唯一，用于代码判断）';

comment on column s_dict_his.dict_label is
'字典显示名称（前端展示文字）';

comment on column s_dict_his.dict_sort is
'排序号，越小越靠前';

comment on column s_dict_his.parent_id is
'父级 ID，0 = 一级节点，用来做树形字典（组织机构、分类层级）';

comment on column s_dict_his.is_default is
'是否默认项：0 否 1 是';

comment on column s_dict_his.is_status is
'状态：0 禁用，1 启用';

comment on column s_dict_his.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_dict_his.create_time is
'数据创建时间';

comment on column s_dict_his.create_by is
'数据创建人';

comment on column s_dict_his.modify_time is
'数据修改时间';

comment on column s_dict_his.modify_by is
'数据修改人';

comment on column s_dict_his.note_msg is
'备注消息';

comment on column s_dict_his.ext_json is
'扩展 JSON 字段，存附加属性（颜色、图标、额外参数，例如告警颜色、图标名称）';

comment on column s_dict_his.op_type is
'操作类型,1 删除，2更新';

comment on column s_dict_his.op_by is
'操作人';

comment on column s_dict_his.op_time is
'操作时间';

alter table s_dict_his
   add constraint PK_S_DICT_HIS primary key (id_no);

/*==============================================================*/
/* Index: sd_tcd2                                               */
/*==============================================================*/
create unique index sd_tcd2 on s_dict_his (
   dict_type ASC,
   dict_code ASC,
   delete_flag ASC
);

/*==============================================================*/
/* Index: sd_parid2                                             */
/*==============================================================*/
create index sd_parid2 on s_dict_his (
   parent_id ASC
);

/*==============================================================*/
/* Table: s_func                                                */
/*==============================================================*/
create table s_func (
   func_id              NUMBER(12)            not null,
   func_code            VARCHAR2(64)          not null,
   func_name            VARCHAR2(128)         not null,
   parent_func_code     VARCHAR2(64),
   func_type            VARCHAR2(32)          not null,
   route_path           VARCHAR2(256),
   sort_no              NUMBER(4)            default 0,
   status               VARCHAR2(16)         default '0'  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_func is
'系统功能编码表（菜单、按钮、接口权限点）';

comment on column s_func.func_id is
'功能主键ID，取自seq_sfunc_id';

comment on column s_func.func_code is
'功能编码，全局唯一';

comment on column s_func.func_name is
'功能名称';

comment on column s_func.parent_func_code is
'父功能编码';

comment on column s_func.func_type is
'功能类型，字典：FUNC_TYPE';

comment on column s_func.route_path is
'前端路由地址';

comment on column s_func.sort_no is
'排序号';

comment on column s_func.status is
'状态，-- ENABLE/DISABLE 字典：FUNC_STATUS';

comment on column s_func.create_time is
'数据创建时间';

comment on column s_func.create_by is
'数据创建人';

comment on column s_func.modify_time is
'数据修改时间';

comment on column s_func.modify_by is
'数据修改人';

comment on column s_func.note_msg is
'备注消息';

alter table s_func
   add constraint PK_S_FUNC primary key (func_id);

/*==============================================================*/
/* Table: s_func_his                                            */
/*==============================================================*/
create table s_func_his (
   func_id              NUMBER(12)            not null,
   func_code            VARCHAR2(64)          not null,
   func_name            VARCHAR2(128)         not null,
   parent_func_code     VARCHAR2(64),
   func_type            VARCHAR2(32)          not null,
   route_path           VARCHAR2(256),
   sort_no              NUMBER(4)            default 0,
   status               VARCHAR2(16)         default '0'  not null,
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512),
   op_type              NUMBER(1)             not null,
   op_by                VARCHAR2(32)          not null,
   op_time              DATE                 default SYSDATE  not null
);

comment on table s_func_his is
'系统功能编码历史表（菜单、按钮、接口权限点）';

comment on column s_func_his.func_id is
'功能主键ID，取自seq_sfunc_id';

comment on column s_func_his.func_code is
'功能编码，全局唯一';

comment on column s_func_his.func_name is
'功能名称';

comment on column s_func_his.parent_func_code is
'父功能编码';

comment on column s_func_his.func_type is
'功能类型，字典：FUNC_TYPE';

comment on column s_func_his.route_path is
'前端路由地址';

comment on column s_func_his.sort_no is
'排序号';

comment on column s_func_his.status is
'状态，-- ENABLE/DISABLE 字典：FUNC_STATUS';

comment on column s_func_his.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_func_his.create_time is
'数据创建时间';

comment on column s_func_his.create_by is
'数据创建人';

comment on column s_func_his.modify_time is
'数据修改时间';

comment on column s_func_his.modify_by is
'数据修改人';

comment on column s_func_his.note_msg is
'备注消息';

comment on column s_func_his.op_type is
'操作类型,1 删除，2更新';

comment on column s_func_his.op_by is
'操作人';

comment on column s_func_his.op_time is
'操作时间';

/*==============================================================*/
/* Index: sfh_idx                                               */
/*==============================================================*/
create index sfh_idx on s_func_his (
   func_id ASC
);
/*==============================================================*/
/* Table: s_org_info                                            */
/*==============================================================*/
create table s_org_info (
   org_id               NUMBER(18)            not null,
   org_name             VARCHAR2(256)         not null,
   org_short_name       VARCHAR2(128)         not null,
   parent_org_id        NUMBER(18)            not null,
   phone_no             VARCHAR2(32),
   fax_no               VARCHAR2(32),
   wgs84_lon            NUMBER(16,6),
   wgs84_lat            NUMBER(16,6),
   address              VARCHAR2(256),
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_org_info is
'组织机构信息表';

comment on column s_org_info.org_id is
'组织机构ID';

comment on column s_org_info.org_name is
'组织机构全名';

comment on column s_org_info.org_short_name is
'组织机构短名';

comment on column s_org_info.parent_org_id is
'父级机构ID';

comment on column s_org_info.phone_no is
'联系电话';

comment on column s_org_info.fax_no is
'传真号';

comment on column s_org_info.wgs84_lon is
'单位地址经度';

comment on column s_org_info.wgs84_lat is
'单位地址纬度';

comment on column s_org_info.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_org_info.create_time is
'数据创建时间';

comment on column s_org_info.create_by is
'数据创建人';

comment on column s_org_info.modify_time is
'数据修改时间';

comment on column s_org_info.modify_by is
'数据修改人';

comment on column s_org_info.note_msg is
'备注消息';

alter table s_org_info
   add constraint PK_S_ORG_INFO primary key (org_id);

/*==============================================================*/
/* Index: sorg_pidx                                             */
/*==============================================================*/
create index sorg_pidx on s_org_info (
   parent_org_id ASC
);

/*==============================================================*/
/* Index: sorg_onx                                              */
/*==============================================================*/
create index sorg_onx on s_org_info (
   org_name ASC
);

/*==============================================================*/
/* Index: sorg_osnx                                             */
/*==============================================================*/
create index sorg_osnx on s_org_info (
   org_short_name ASC
);

/*==============================================================*/
/* Table: s_permission                                          */
/*==============================================================*/
create table s_permission (
   perm_id              VARCHAR2(36)          not null,
   parent_perm_id       VARCHAR2(36),
   perm_code            VARCHAR2(128)         not null,
   perm_name            VARCHAR2(128)         not null,
   perm_type            NUMBER(8)             not null,
   menu_path            VARCHAR2(256),
   comp_path            VARCHAR2(256),
   icon_path            VARCHAR2(256),
   sort_order           NUMBER(8)            default 0,
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_permission is
'记录系统权限信息';

comment on column s_permission.perm_id is
'权限ID';

comment on column s_permission.parent_perm_id is
'父级ID';

comment on column s_permission.perm_code is
'权限编码';

comment on column s_permission.perm_name is
'权限名称';

comment on column s_permission.perm_type is
'权限类型：1-菜单，2-按钮，3-接口，4-操作';

comment on column s_permission.menu_path is
'菜单路径';

comment on column s_permission.comp_path is
'组件路径';

comment on column s_permission.icon_path is
'图标路径';

comment on column s_permission.sort_order is
'排序';

comment on column s_permission.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_permission.create_time is
'数据创建时间';

comment on column s_permission.create_by is
'数据创建人';

comment on column s_permission.modify_time is
'数据修改时间';

comment on column s_permission.modify_by is
'数据修改人';

comment on column s_permission.note_msg is
'备注消息';

alter table s_permission
   add constraint PK_S_PERMISSION primary key (perm_id);

/*==============================================================*/
/* Index: s_parent_idx                                          */
/*==============================================================*/
create index s_parent_idx on s_permission (
   parent_perm_id ASC
);

/*==============================================================*/
/* Table: s_role_func                                           */
/*==============================================================*/
create table s_role_func (
   role_id              VARCHAR2(36)          not null,
   func_id              NUMBER(12)            not null,
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_role_func is
'角色表 s_role：角色 - 功能中间表 s_role_func，存 func_code，不存 func_id';

comment on column s_role_func.role_id is
'取自系统角色表 s_role_info';

comment on column s_role_func.func_id is
'取自系统功能编码表';

comment on column s_role_func.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_role_func.create_time is
'数据创建时间';

comment on column s_role_func.create_by is
'数据创建人';

comment on column s_role_func.modify_time is
'数据修改时间';

comment on column s_role_func.modify_by is
'数据修改人';

comment on column s_role_func.note_msg is
'备注消息';

/*==============================================================*/
/* Index: srf_rf_idx                                            */
/*==============================================================*/
create unique index srf_rf_idx on s_role_func (
   role_id ASC,
   func_id ASC,
   delete_flag ASC
);

/*==============================================================*/
/* Table: s_role_info                                           */
/*==============================================================*/
create table s_role_info (
   role_id              VARCHAR2(36)          not null,
   role_code            VARCHAR2(32)          not null,
   role_name            VARCHAR2(128)         not null,
   role_desc            VARCHAR2(512),
   role_sort_no         NUMBER(8),
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_role_info is
'记录系统中所有角色';

comment on column s_role_info.role_id is
'取自uuid';

comment on column s_role_info.role_code is
'角色编码';

comment on column s_role_info.role_name is
'角色中文名称';

comment on column s_role_info.role_desc is
'角色功能描述';

comment on column s_role_info.role_sort_no is
'排序号';

comment on column s_role_info.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_role_info.create_time is
'数据创建时间';

comment on column s_role_info.create_by is
'数据创建人';

comment on column s_role_info.modify_time is
'数据修改时间';

comment on column s_role_info.modify_by is
'数据修改人';

comment on column s_role_info.note_msg is
'备注消息';

alter table s_role_info
   add constraint PK_S_ROLE_INFO primary key (role_id);

/*==============================================================*/
/* Table: s_role_permission                                     */
/*==============================================================*/
create table s_role_permission (
   id_no                VARCHAR2(36)          not null,
   role_id              VARCHAR2(36)          not null,
   perm_id              VARCHAR2(36)          not null,
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_role_permission is
'角色权限关联表';

comment on column s_role_permission.id_no is
'角色权限流水取自UUID';

comment on column s_role_permission.role_id is
'取自s_role_info';

comment on column s_role_permission.perm_id is
'权限ID,取自 s_permission';

comment on column s_role_permission.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_role_permission.create_time is
'数据创建时间';

comment on column s_role_permission.create_by is
'数据创建人';

comment on column s_role_permission.modify_time is
'数据修改时间';

comment on column s_role_permission.modify_by is
'数据修改人';

comment on column s_role_permission.note_msg is
'备注消息';

alter table s_role_permission
   add constraint PK_S_ROLE_PERMISSION primary key (id_no);

/*==============================================================*/
/* Table: s_service_addr                                        */
/*==============================================================*/
create table s_service_addr (
   id_no                NUMBER(16)            not null,
   s_name               VARCHAR2(128)         not null,
   s_type               NUMBER(1)             not null,
   f_i_v4_ip            VARCHAR2(64)          not null,
   f_i_v4_port          NUMBER(8)             not null,
   f_i_v6_ip            VARCHAR2(64),
   f_i_v6_port          NUMBER(8),
   s_i_v4_ip            VARCHAR2(64),
   s_i_v4_port          NUMBER(8),
   s_i_v6_ip            VARCHAR2(64),
   s_i_v6_port          NUMBER(8),
   f_e_v4_ip            VARCHAR2(64),
   f_e_v4_port          NUMBER(8),
   f_e_v6_ip            VARCHAR2(64),
   f_e_v6_port          NUMBER(8),
   s_e_v4_ip            VARCHAR2(64),
   s_e_v4_port          NUMBER(8),
   s_e_v6_ip            VARCHAR2(64),
   s_e_v6_port          NUMBER(8),
   http_i_address       VARCHAR2(256),
   http_e_address       VARCHAR2(256),
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_service_addr is
'系统使用的服务器地址，包括视频服务器，上传附件服务器等';

comment on column s_service_addr.id_no is
'主键ID，为了查询删除方便，取自seq_srv_addr_id';

comment on column s_service_addr.s_name is
'服务器名称';

comment on column s_service_addr.s_type is
'服务器类型，1 通信服务器，2 视频服务器，3 附件服务器，4 消息推送服务器';

comment on column s_service_addr.f_i_v4_ip is
'服务器内网IPV4';

comment on column s_service_addr.f_i_v4_port is
'服务器内网端口V4';

comment on column s_service_addr.f_i_v6_ip is
'服务器内网IPV6';

comment on column s_service_addr.f_i_v6_port is
'服务器内网端口IPV6';

comment on column s_service_addr.s_i_v4_ip is
'内网备用IPV4';

comment on column s_service_addr.s_i_v4_port is
'内网备用端口IPV4';

comment on column s_service_addr.s_i_v6_ip is
'内网备用IPV6';

comment on column s_service_addr.s_i_v6_port is
'内网备用端口IPV6';

comment on column s_service_addr.f_e_v4_ip is
'服务器外网IPV4';

comment on column s_service_addr.f_e_v4_port is
'服务器外网端口V4';

comment on column s_service_addr.f_e_v6_ip is
'服务器外网IPV6';

comment on column s_service_addr.f_e_v6_port is
'服务器外网端口IPV6';

comment on column s_service_addr.s_e_v4_ip is
'外网备用IPV4';

comment on column s_service_addr.s_e_v4_port is
'外网备用端口IPV4';

comment on column s_service_addr.s_e_v6_ip is
'外网备用IPV6';

comment on column s_service_addr.s_e_v6_port is
'外网备用端口IPV6';

comment on column s_service_addr.http_i_address is
'www内网地址';

comment on column s_service_addr.http_e_address is
'www外网地址';

comment on column s_service_addr.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_service_addr.create_time is
'数据创建时间';

comment on column s_service_addr.create_by is
'数据创建人';

comment on column s_service_addr.modify_time is
'数据修改时间';

comment on column s_service_addr.modify_by is
'数据修改人';

comment on column s_service_addr.note_msg is
'备注消息';

alter table s_service_addr
   add constraint PK_S_SERVICE_ADDR primary key (id_no);

/*==============================================================*/
/* Table: s_user_data_permission                                */
/*==============================================================*/
create table s_user_data_permission (
   id_no                VARCHAR2(36)          not null,
   user_code            VARCHAR2(32)          not null,
   data_type            VARCHAR2(64)          not null,
   data_id              VARCHAR2(36)          not null,
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_user_data_permission is
'用户数据权限扩展表';

comment on column s_user_data_permission.id_no is
'流水取自uuid';

comment on column s_user_data_permission.user_code is
'用户编码';

comment on column s_user_data_permission.data_type is
'数据类型';

comment on column s_user_data_permission.data_id is
'数据ID';

comment on column s_user_data_permission.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_user_data_permission.create_time is
'数据创建时间';

comment on column s_user_data_permission.create_by is
'数据创建人';

comment on column s_user_data_permission.modify_time is
'数据修改时间';

comment on column s_user_data_permission.modify_by is
'数据修改人';

comment on column s_user_data_permission.note_msg is
'备注消息';

alter table s_user_data_permission
   add constraint PK_S_USER_DATA_PERMISSION primary key (id_no);

/*==============================================================*/
/* Index: sudp_uidx                                             */
/*==============================================================*/
create index sudp_uidx on s_user_data_permission (
   user_code ASC
);

/*==============================================================*/
/* Table: s_user_role                                           */
/*==============================================================*/
create table s_user_role (
   id_no                VARCHAR2(36)          not null,
   user_code            VARCHAR2(32)          not null,
   role_id              VARCHAR2(36)          not null,
   delete_flag          NUMBER(1)            default 0  not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32)          not null,
   modify_time          DATE,
   modify_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
);

comment on table s_user_role is
'记录用户角色';

comment on column s_user_role.id_no is
'本表记录流水号，取自uuid';

comment on column s_user_role.user_code is
'用户编码';

comment on column s_user_role.role_id is
'角色编码，取自s_role表';

comment on column s_user_role.delete_flag is
'删除标志，0 正常，1 删除';

comment on column s_user_role.create_time is
'数据创建时间';

comment on column s_user_role.create_by is
'数据创建人';

comment on column s_user_role.modify_time is
'数据修改时间';

comment on column s_user_role.modify_by is
'数据修改人';

comment on column s_user_role.note_msg is
'备注消息';

alter table s_user_role
   add constraint PK_S_USER_ROLE primary key (id_no);

/*==============================================================*/
/* Index: su_role_uidx                                          */
/*==============================================================*/
create index su_role_uidx on s_user_role (
   user_code ASC
);

/*==============================================================*/
/* Table: w_alarm_data                                          */
/*==============================================================*/
create table w_alarm_data (
   alarm_data_id        VARCHAR2(48)          not null,
   alarm_no             NUMBER(4)             not null,
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   org_id               NUMBER(18)            not null,
   m_driverid           VARCHAR2(32),
   s_driverid           VARCHAR2(32),
   sup_empid            VARCHAR2(32),
   wgs84_lon            NUMBER(16,6)          not null,
   wgs84_lat            NUMBER(16,6)          not null,
   bsh_lon              NUMBER(16,6)          not null,
   bsh_lat              NUMBER(16,6)          not null,
   alt                  NUMBER(8,2)           not null,
   speed                NUMBER(4)             not null,
   direction            NUMBER(3)             not null,
   process_mode         NUMBER(2),
   process_empid        VARCHAR2(32),
   process_time         DATE,
   alarm_msg            VARCHAR2(1024)        not null,
   status_flag          NUMBER(1)            default 1  not null,
   alarm_start_time     DATE,
   alarm_end_time       DATE,
   level_id             VARCHAR2(64)          not null,
   process_flag         NUMBER(1)             not null,
   address              VARCHAR2(512),
   cmd_id               VARCHAR2(64)          not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(32),
   note_msg             VARCHAR2(512)
)
PARTITION BY RANGE (create_time)
INTERVAL (NUMTOYMINTERVAL(1, 'MONTH'))
(
    PARTITION p_alarm_202611 VALUES LESS THAN (TO_DATE('2026-12-01','YYYY-MM-DD'))
)
ENABLE ROW MOVEMENT
   pctfree 10
   initrans 1
   storage
   (
       initial 64K
       next 1024K
       minextents 1
       maxextents unlimited
   )
   tablespace vms3_data
   logging
   nocompress
   indexing on;

comment on table w_alarm_data is
'记录车辆产生的报警信息及报警处理信息';

comment on column w_alarm_data.alarm_data_id is
'报警记录编码,vechle_id+报警时间戳+报警编号(取自s_alarm_code中，4位，前面补零)+seq_alarm_id';

comment on column w_alarm_data.alarm_no is
'报警编码';

comment on column w_alarm_data.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column w_alarm_data.org_id is
'车辆归属的组织机构';

comment on column w_alarm_data.m_driverid is
'驾驶员employee_id';

comment on column w_alarm_data.s_driverid is
'副驾驶employee_id';

comment on column w_alarm_data.sup_empid is
'押运员employee_id';

comment on column w_alarm_data.process_mode is
'处理方式';

comment on column w_alarm_data.process_empid is
'处理人';

comment on column w_alarm_data.process_time is
'监控员处理报警的时间';

comment on column w_alarm_data.alarm_msg is
'报警详情';

comment on column w_alarm_data.status_flag is
'报警是否有效,0 无效，1有效';

comment on column w_alarm_data.alarm_start_time is
'报警开始时间';

comment on column w_alarm_data.alarm_end_time is
'报警结束时间';

comment on column w_alarm_data.level_id is
'报警级别';

comment on column w_alarm_data.process_flag is
'报警是否处理，1 已处理，0未处理';

comment on column w_alarm_data.address is
'报警位置';

comment on column w_alarm_data.cmd_id is
'处理发送的指令类型';

comment on column w_alarm_data.create_time is
'系统生成插入报警表时间';

comment on column w_alarm_data.create_by is
'报警记录入库操作人';

/*==============================================================*/
/* Index: w_alarm_time_idx                                      */
/*==============================================================*/
create index w_alarm_time_idx on w_alarm_data (
   create_time ASC
)
storage (maxextents unlimited);

/*==============================================================*/
/* Index: w_alarm_ve_idx                                        */
/*==============================================================*/
create index w_alarm_ve_idx on w_alarm_data (
   vehicle_id ASC
);

/*==============================================================*/
/* Index: w_alarm_veidnox                                       */
/*==============================================================*/
create index w_alarm_veidnox on w_alarm_data (
   ve_id_no ASC
);

/*==============================================================*/
/* Index: w_alarm_typex                                         */
/*==============================================================*/
create index w_alarm_typex on w_alarm_data (
   alarm_no ASC
);

/*==============================================================*/
/* Index: w_alarm_proc_by                                       */
/*==============================================================*/
create index w_alarm_proc_by on w_alarm_data (
   process_empid ASC
);

/*==============================================================*/
/* Index: w_alarm_mdriveid                                      */
/*==============================================================*/
create index w_alarm_mdriveid on w_alarm_data (
   m_driverid ASC
);

/*==============================================================*/
/* Table: w_alarm_evidence                                      */
/*==============================================================*/
create table w_alarm_evidence (
   alarm_data_id        VARCHAR2(48)          not null,
   alarm_no             NUMBER(4)             not null,
   ve_id_no             NUMBER(16)            not null,
   vehicle_id           VARCHAR2(32)          not null,
   org_id               NUMBER(18)            not null,
   evi_type             VARCHAR2(64)          not null,
   evidence_address     VARCHAR2(512)         not null,
   create_time          DATE                 default SYSDATE  not null,
   create_by            VARCHAR2(512),
   note_msg             VARCHAR2(512)
);

comment on table w_alarm_evidence is
'记录视频和主动安全等设备产生的报警证据
纵表，一个报警记录编码，可以存储多条报警证据信息';

comment on column w_alarm_evidence.alarm_data_id is
'报警记录编码
vechle_id+报警时间戳+报警类型';

comment on column w_alarm_evidence.alarm_no is
'报警类型,取自s_alarm_code';

comment on column w_alarm_evidence.vehicle_id is
'车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆';

comment on column w_alarm_evidence.org_id is
'车辆归属的组织机构';

comment on column w_alarm_evidence.evi_type is
'1视频证据，2图片证据，3文件证据';

comment on column w_alarm_evidence.evidence_address is
'保存报警证据的文件链接';

comment on column w_alarm_evidence.create_time is
'系统生成插入报警表时间';

comment on column w_alarm_evidence.create_by is
'报警记录入库操作人';

/*==============================================================*/
/* Index: vei_alarm_idx                                         */
/*==============================================================*/
create index vei_alarm_idx on w_alarm_evidence (
   alarm_data_id ASC
);

/*==============================================================*/
/* Index: vei_alarm_vehiid                                      */
/*==============================================================*/
create index vei_alarm_vehiid on w_alarm_evidence (
   vehicle_id ASC
);

/*==============================================================*/
/* Index: vei_alarm_time                                        */
/*==============================================================*/
create index vei_alarm_time on w_alarm_evidence (
   create_time ASC
);

/*==============================================================*/
/* Index: vei_alarm_vidnox                                      */
/*==============================================================*/
create index vei_alarm_vidnox on w_alarm_evidence (
   ve_id_no ASC
);

/*==============================================================*/
/* Table: w_login_log                                           */
/*==============================================================*/
create table w_login_log (
   user_code            VARCHAR2(32)          not null,
   ph_no                VARCHAR2(16)          not null,
   session_id           VARCHAR2(128),
   login_time           DATE                 default SYSDATE  not null,
   logout_time          DATE,
   login_ip             VARCHAR2(64),
   client_info          VARCHAR2(512),
   login_status         NUMBER(2),
   logout_type          NUMBER(2),
   create_time          DATE                 default SYSDATE  not null
)
PARTITION BY RANGE (create_time)
INTERVAL (NUMTOYMINTERVAL(1, 'MONTH'))
(
    PARTITION p_login_log_202611 VALUES LESS THAN (TO_DATE('2026-12-01','YYYY-MM-DD'))
)
ENABLE ROW MOVEMENT
tablespace vms3_data;

comment on table w_login_log is
'记录系统用户登录时间，按月分表';

comment on column w_login_log.user_code is
'用户编码';

comment on column w_login_log.ph_no is
'用户手机号';

comment on column w_login_log.session_id is
'会话唯一标识（JWT/Token 的 jti，重点！区分多端登录）';

comment on column w_login_log.login_time is
'登录时间';

comment on column w_login_log.logout_time is
'退出时间,NULL = 在线 / 异常掉线';

comment on column w_login_log.login_ip is
'登录 IP';

comment on column w_login_log.client_info is
'客户端信息：WinUI3、版本号、设备标识';

comment on column w_login_log.login_status is
'登录结果：1 成功，0 失败';

comment on column w_login_log.logout_type is
'退出类型：0 - 未退出，1 - 主动退出，2 - 超时踢出，3 - 强制下线，4 - 客户端异常崩溃';

comment on column w_login_log.create_time is
'数据创建时间';

/*==============================================================*/
/* Index: wll_ucdx                                              */
/*==============================================================*/
create index wll_ucdx on w_login_log (
   user_code ASC
);

/*==============================================================*/
/* Index: wll_phx                                               */
/*==============================================================*/
create index wll_phx on w_login_log (
   ph_no ASC
);

/*==============================================================*/
/* Index: wll_ltx                                               */
/*==============================================================*/
create index wll_ltx on w_login_log (
   login_time ASC
);

/*==============================================================*/
/* Table: w_oper_log                                            */
/*==============================================================*/
create table w_oper_log (
   id_no                NUMBER(18)            not null,
   oper_user_id         VARCHAR2(32)          not null,
   oper_account         VARCHAR2(32)          not null,
   oper_name            VARCHAR2(32)          not null,
   oper_time            DATE                  not null,
   oper_ip              VARCHAR2(64),
   terminal_info        VARCHAR2(256),
   oper_type            VARCHAR2(64)          not null,
   func_code            VARCHAR2(64)          not null,
   bill_no              VARCHAR2(40),
   data_id              VARCHAR2(128),
   menu_name            VARCHAR2(128)         not null,
   table_name           VARCHAR2(128),
   before_data          CLOB,
   after_data           CLOB,
   oper_content         VARCHAR2(1000),
   result_flag          NUMBER(1)             not null,
   err_msg              CLOB,
   create_by            VARCHAR2(32)          not null,
   create_time          DATE                 default SYSDATE  not null
)
PARTITION BY RANGE (create_time)
INTERVAL (NUMTOYMINTERVAL(1, 'MONTH'))
(
    PARTITION p_oper_log_202611 VALUES LESS THAN (TO_DATE('2026-12-01','YYYY-MM-DD'))
)
ENABLE ROW MOVEMENT
tablespace VMS3_DATA;

comment on table w_oper_log is
'不可删除：日志只新增，不做 update/delete，禁止软删除，杜绝篡改操作记录；
全链路溯源：记录人、操作时间、终端、单据、操作类型、前后数据、IP；
区分操作粒度：登录、查询、新增、编辑、删除、审核、作废、导出、打印、批量计费、批量开票分开记录；
数据快照留存：修改类操作存变更前后 JSON，方便审计追溯差异；
轻量高效：高频查询不关联大业务表，关键字段建索引。
按月分表';

comment on column w_oper_log.id_no is
'取自seq_opr_log';

comment on column w_oper_log.oper_user_id is
'操作人员工ID，关联d_employee_msg';

comment on column w_oper_log.oper_account is
'登录账号';

comment on column w_oper_log.oper_name is
'操作人姓名';

comment on column w_oper_log.oper_time is
'操作时间';

comment on column w_oper_log.oper_ip is
'客户端IP地址';

comment on column w_oper_log.terminal_info is
'浏览器/PC终端标识';

comment on column w_oper_log.oper_type is
'操作类型';

comment on column w_oper_log.func_code is
'功能编码，全局唯一';

comment on column w_oper_log.bill_no is
'业务单据号（修改的业务数据编码）';

comment on column w_oper_log.data_id is
'操作数据主键ID，多个逗号分隔';

comment on column w_oper_log.menu_name is
'操作菜单名称';

comment on column w_oper_log.table_name is
'操作业务表名';

comment on column w_oper_log.before_data is
'修改前数据JSON，新增为空';

comment on column w_oper_log.after_data is
'修改后数据JSON，删除为空';

comment on column w_oper_log.oper_content is
'操作简短描述';

comment on column w_oper_log.result_flag is
'操作结果：1成功 0失败';

comment on column w_oper_log.err_msg is
'失败异常信息';

comment on column w_oper_log.create_by is
'固定系统sys，日志不允许人工修改';

comment on column w_oper_log.create_time is
'日志入库时间';

alter table w_oper_log
   add constraint PK_W_OPER_LOG primary key (id_no);

/*==============================================================*/
/* Index: log_user_x                                            */
/*==============================================================*/
create index log_user_x on w_oper_log (
   oper_user_id ASC
);

/*==============================================================*/
/* Index: log_time_x                                            */
/*==============================================================*/
create index log_time_x on w_oper_log (
   oper_time ASC
);

/*==============================================================*/
/* Index: log_bill_x                                            */
/*==============================================================*/
create index log_bill_x on w_oper_log (
   bill_no ASC
);

/*==============================================================*/
/* Index: log_type_x                                            */
/*==============================================================*/
create index log_type_x on w_oper_log (
   oper_type ASC
);

/*==============================================================*/
/* Index: log_table_x                                           */
/*==============================================================*/
create index log_table_x on w_oper_log (
   table_name ASC
);

