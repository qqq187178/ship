ix_space=0--通用的x，pad适配用偏移量
techPad_space=0--科技面板的指引步骤，pad专用的偏移量
if G_isIphoneX() == true then
    ix_space=-60
end
if G_is5x(1, 0)==0 then
    ix_space=90
    techPad_space=20
end

hcgcGuidCfg=
{
    --挑战关卡第X关并胜利
    {
        {stepId=1,flickerPos=ccp(320,(G_SH-460)*0.5+36),toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH/2-350)},
    },

    {
        {stepId=1,flickerPos=ccp(90,50),toStepId=2,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH*0.3)},
        {stepId=2,flickerPos=ccp(450,G_SH-(G_SH-620)*0.5-80),toStepId=4},
        {stepId=3,flickerPos=ccp(520,G_SH-(G_SH-620)*0.5-220),toStepId=4,havePanel=true,panelPos=ccp(G_SW*0.5,100)},
        {stepId=4,flickerPos=ccp(520,G_SH-(G_SH-620)*0.5-220),toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,100)},
    },

    {
        {stepId=1,flickerPos=ccp(360,50),toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH*0.3)},
    },

    {
        {stepId=1,flickerPos=ccp(90,50),toStepId=2,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH*0.3)},
        {stepId=2,flickerPos=ccp(320,G_SH-(G_SH-620)*0.5-630+80),toStepId=3},
        {stepId=3,flickerPos=ccp(320,G_SH*0.5),toStepId=0},

        -- 指引升级主基地
        {stepId=4,flickerPos=ccp(G_SW-40,370),toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH*0.5)},

        -- 指引升级 --快速
        {stepId=5,flickerPos=ccp(G_SW*0.25,50),toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH*0.3)},
        -- 指引升级 --普通
        {stepId=6,flickerPos=ccp(G_SW*0.75,50),toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH*0.3)},

        {stepId=7,flickerPos=ccp(G_SW*0.5,50),toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH*0.5)},
    },

    {
        {stepId=1,flickerPos=ccp(135,155),toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH*0.5)},
    },

    {
        {stepId=1,toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH*0.5)},
    },
    -- 7首次背包满指引
    {
        {stepId=1,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH-330),toStepId=2},
        {stepId=2,havePanel=true,panelPos=ccp(G_SW*0.5,G_SH-380),flickerPos=ccp(400,50),toStepId=3},
        {stepId=3,havePanel=true,panelPos=ccp(G_SW*0.5,200),flickerPos=ccp(100,G_SH-(G_SH-620)*0.5-120),toStepId=4},
        {stepId=4,toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,200)},
    },
    -- 8 目标8奖励领取后，回到合成玩法界面
    {
        -- 点击合成界面任务按钮
        {stepId=1,havePanel=false,panelPos=ccp(G_SW*0.5,400),flickerPos=ccp(100,60),toStepId=2},
        -- 选中“任务”页签
        {stepId=2,havePanel=false,panelPos=ccp(G_SW*0.5,200),flickerPos=ccp(G_SW-180,G_SH-(G_SH-620)*0.5-80),toStepId=3},
        -- 点击领取按钮
        {stepId=3,toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,150), flickerPos=ccp(G_SW-130,G_SW*0.5)},
    },
    -- 9 目标10奖励领取后，回到主界面,解锁建筑位
    {
        -- 主界面背包
        {stepId=1,flickerPos=ccp(530,50),toStepId=2},
        -- 背包界面，第三个按钮
        {stepId=2,flickerPos=ccp(395,G_SH-105),toStepId=3},
        -- 第一个道具使用按钮
        {stepId=3,flickerPos=ccp(530,G_SH-200),toStepId=4},
        -- 关闭按钮
        {stepId=4,flickerPos=ccp(580,G_SH-50),toStepId=5},
        -- 主界面购买建造位
        {stepId=5,flickerPos=ccp(40,G_SH-580),toStepId=6},
        -- 确认购买
        {stepId=6,flickerPos=ccp(190,G_SH-705+ix_space),toStepId=7},
        --  确认成功
        {stepId=7,flickerPos=ccp(320,G_SH-705+ix_space),toStepId=8},
        -- 主界面建造位
        {stepId=8,flickerPos=ccp(40,G_SH-500),toStepId=9},
        -- 闲聊
        {stepId=9,havePanel=true,panelPos=ccp(G_SW*0.5,220),clickToNext=true,toStepId=10},
        -- 关闭按钮
        {stepId=10,flickerPos=ccp(G_SW-50,G_SH-50),toStepId=11},
        -- 指引关卡
        {stepId=11,toStepId=0,flickerPos=ccp(180,50)},
    },
    -- 10 目标12奖励领取后，回到主界面
    {
        -- 指引点击“海兵方阵”
        {stepId=1,flickerPos=ccp(G_SW/2-90,G_SH/2-80),portFocus=ccp(-560,-1040), toStepId=2},
        -- 指引点击“一键配备”按钮
        {stepId=2,flickerPos=ccp(550,440), toStepId=3},
        -- 指引点击“关闭”按钮
        {stepId=3,flickerPos=ccp(G_SW-50,G_SH-50),toStepId=4,havePanel=true,panelPos=ccp(G_SW/2,G_SH/2-350)},
        -- 回到主界面，指引点击“关卡”，结束指引
        {stepId=4,toStepId=0,flickerPos=ccp(180,50)},
        
    },
    -- 11 目标15奖励领取后，回到主界面
    {
        -- 指引点击“配件”建筑
        {stepId=1,flickerPos=ccp(G_SW/2-90,G_SH/2-80),havePanel=true,panelPos=ccp(G_SW*0.5,120),portFocus=ccp(-286,-1450), toStepId=2},
        -- 指引第一个空位
        {stepId=2,havePanel=true,panelPos=ccp(G_SW*0.5,120),flickerPos=ccp(20 + 30 + ((G_VisibleSizeWidth - 40 * 2)/4)/2,(G_VisibleSizeHeight-260)/3 + 40 + 150), toStepId=3},
        -- 确认
        {stepId=3,flickerPos=ccp(168,G_SH-705+ix_space),toStepId=4},
        -- 指引点击第一关的“前往”图标
        {stepId=4,flickerPos=ccp(570, G_SH-335),havePanel=true,panelPos=ccp(G_SW*0.5,120), toStepId=5},
        -- 最大战力
        {stepId=5,flickerPos=ccp(G_SW*0.5,80),toStepId=6},
        -- 进攻按钮
        {stepId=6,flickerPos=ccp(520,80),toStepId=7},
        -- 隐藏等待
        {stepId=7,toStepId=8},
        -- 指引点击“关闭”按钮
        {stepId=8,flickerPos=ccp(G_SW-50,G_SH-50),toStepId=9,havePanel=true,panelPos=ccp(G_SW/2,G_SH/2-350)},
        -- 回到主界面，指引点击建造位，结束指引
        {stepId=9,toStepId=0,flickerPos=ccp(40,G_SH-500)},
    },
    -- 12 当第一次合成获得{物品id}时，且在合成界面时
    {
        -- 默认选中{物品id}，指引点击{物品id}，并显示引导员对话框
        {stepId=1,toStepId=2,havePanel=true,panelPos=ccp(G_SW*0.5,120), flickerPos=ccp(1,1)},
        -- 获得物品，显示引导员对话框
        {stepId=2,toStepId=0,havePanel=true,panelPos=ccp(G_SW*0.5,120)},
        
    },
}