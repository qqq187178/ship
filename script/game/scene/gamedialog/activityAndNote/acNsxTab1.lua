acNsxTab1=commonDialog:new()

function acNsxTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.costLabel = nil
    self.rewardBtn = nil

    self.selectMul = false -- 是否勾选10倍收益
    self.mulSp = nil -- 10倍收益图标
    self.mulDesc = nil -- 10倍收益说明文字
    self.selectBtn = nil -- 10倍收益按钮

    self.bar = nil -- 右侧把手
    --self.bgLayer = nil -- 下方的背景
    
    self.turnSingleAreaH = 73 -- 转动区域每个图标占的高度
    self.turnNum = 3 -- 转动区域个数

    self.particleS = nil -- 粒子效果
    self.addParticlesTs = nil -- 添加粒子效果的时间
    self.playIds = nil -- 播放动画最终停止的位置

    self.state = 0 -- 0 正常 1 点击抽取 2 后台返回结果 3 动画播放结束

    self.spTb1={}
    self.spTb2={}
    self.spTb3={}
    self.selectPositionY=0
    self.spTb1Speed=nil
    self.spTb2Speed=nil
    self.spTb3Speed=nil
    self.moveDis=0
    self.isStop1=nil
    self.isStop2=nil
    self.isStop3=nil
    self.moveDisNum=10

    self.desTv = nil -- 面板上的说明信息
    self.metalSpTable = {} -- 边框动画效果
    self.touchDialogBg = nil

    self.currentCanGetReward = nil
    self.lastMul = nil -- 抽取后后台返回的模式

    spriteController:addPlist("public/slotMachine2.plist")
    spriteController:addTexture("public/slotMachine2.png")


    return nc
end 

function acNsxTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acNsxTab1:initTableView()
    local vo=acNsxVoApi:getAcVo()

    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            self:updateUI()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("nsx.tab1.refresh",refreshListener)

    if vo.acEt - base.serverTime < 86400 then
        self.acInTime=false
    else
        self.acInTime=true
    end
    --拉霸动画相关

    --坐标的table？
    local tbP = {}
    tbP[1]=60+self.turnSingleAreaH
    tbP[2]=tbP[1]-self.turnSingleAreaH-20
    tbP[3]=tbP[1]+self.turnSingleAreaH+20
    self.tbP=tbP
    self.selectPositionY=tbP[1]

    --触摸停止动画
    local function touchDialog()
        if self.state == 2 then
          PlayEffect(audioCfg.mouseClick)
          self.state = 3
          -- 暂停动画
          -- self:close()
        end
    end

    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect)
    self.touchDialogBg:setOpacity(0)
    self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
    self.touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.touchDialogBg,1)

    if vo.appear == 1 then
        G_addSp(self.bgLayer, ccp(G_SW*0.5,G_SH-650), "acNsx_nsx.png", {anchorCcp=ccp(0.5,0.5)})
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tvBkg=G_addSp(self.bgLayer, ccp(G_SW*0.5,G_SH-155), "acNsx_lottery_bkg.png", {anchorCcp=ccp(0.5,1)})--拉霸背景图片
    local mix=G_getW(tvBkg)*0.5
    local miy=G_getH(tvBkg)/2+5
    local mixTb={mix-100, mix, mix+100}
    local mixTb2={mix-145, mix-45, mix+55, mix+150}--&&火花特效的坐标
    if vo.appear == 2 then
        mixTb={mix-84, mix, mix+84}
        mixTb2={mix-135, mix-40, mix+50, mix+140}
        miy=G_getH(tvBkg)/2
    end
    for i=1,3 do
        local lotterySP = G_addSp(tvBkg, ccp(mixTb[i],miy), "acNsx_lottery_mid.png", {anchorCcp=ccp(0.5,0.5), childNum=1})--拉霸轮子
        if vo.appear == 2 then
            lotterySP:setOpacity(0)
        end
    end
    self.lightTb={}
    for i=1,4 do
        self.lightTb[i]=G_addSp(tvBkg, ccp(mixTb2[i],miy-10), "acNsx_rankList_other1.png", {scale=1, anchorCcp=ccp(0.5,1), childNum=30})--&&火花特效的图片
        self.lightTb[i]:setVisible(false)
    end
--112
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBkg:getContentSize().width,105),nil)--滚动图片的tv
    tvBkg:addChild(self.tv,2)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(30,30))
    if vo.appear == 2 then
        self.tv:setPosition(ccp(5,15))
    end

    local function startFun()--&&
        self:getReward()
    end

    -----------------
    --Bkg
    G_addSp(self.bgLayer, ccp(G_SW/2,-150), "acNsx_fillBkg.png", {anchorCcp=ccp(0.5,0), scale=100,childNum=0})
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if vo.appear == 1 then
        self.tab1Bkg=CCSprite:create("public/acNsx/acNsxTiny/acNsx_tab1_bkg.jpg")
    else
        self.tab1Bkg=CCSprite:create("public/acNsx/acNsxC2/acNsx_c2_tab1_bkg.jpg")
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.tab1Bkg:setAnchorPoint(ccp(0.5,0.5))
    self.tab1Bkg:setOpacity(255)
    self.tab1Bkg:setPosition(G_SW/2,G_is5x(G_SH-600,G_SH-600))-- -180
    -- self.tab1Bkg:setScale(math.max(G_SW/self.tab1Bkg:getContentSize().width,(G_SH-80)/self.tab1Bkg:getContentSize().height))
    self.bgLayer:addChild(self.tab1Bkg)
    if vo.appear == 1 then
    else
        self.tab1Bkg:setScale(math.max(G_SW/self.tab1Bkg:getContentSize().width,(G_SH-80)/self.tab1Bkg:getContentSize().height))
        self.tab1Bkg:setAnchorPoint(ccp(0.5,1))
        self.tab1Bkg:setPosition(G_SW/2,G_is5x(G_SH-80,G_SH-80))-- -180
    end

    

    --tv容器
    self.tvW=G_SW
    self.cellH=150
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.nsxTv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, G_SH), callFun, callFun2, self.cellH, self.tvLen)
    
end

function acNsxTab1:tvHandler(cell,idx,cellH)
    local vo=acNsxVoApi:getAcVo()
    if self.acInTime==false then
        vo.task[1][1] = 0
        vo.task[2][1] = 0
        vo.task[1][2] = 0
        vo.task[2][2] = 0
        vo.nsx_p1 = 0
    end

    --计算是否可领取奖励以及按钮绑定的方法
    local canReward1 = false
    local canReward2 = false
    local btn1Lb = getlocal("activity_heartOfIron_goto")
    local btn2Lb = getlocal("activity_heartOfIron_goto")
    if vo.task[1][1]-vo.task[1][2]*vo.acCfg.taskList[1].value >= vo.acCfg.taskList[1].value then
        canReward1 = true
        btn1Lb = getlocal("daily_scene_get")
    end
    if vo.task[2][1]-vo.task[2][2]*vo.acCfg.taskList[2].value >= vo.acCfg.taskList[2].value then
        canReward2 = true
        btn2Lb = getlocal("daily_scene_get")
    end

    local function task1Reward()
        if vo.acEt - base.serverTime < 86400 then--如果已经到了领奖时间
            self.acInTime=false
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zlhk_endToReward"),30)
            self:updateUI()
        else
            if canReward1 == true then
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.nsx then
                        G_dadian2("ac_nsx_task_1",math.floor((vo.task[1][1]-(vo.task[1][2]*vo.acCfg.taskList[1].value))/vo.acCfg.taskList[1].value))
                        acNsxVoApi:updateData(sData.data.nsx) 
                        FormatItem2(sData.data.nsx.reward, true, true)
                        self:updateUI()
                    end
                end
                socketHelper:nsx_task(1,realSwitchSubTab)
            else
                if self.parent then
                    self.parent:close()
                end
                vipVoApi:showRechargeDialog(self.layerNum)
            end
        end
    end

    local function task2Reward()
        if vo.acEt - base.serverTime < 86400 then--如果已经到了领奖时间
            self.acInTime=false
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zlhk_endToReward"),30)
            self:updateUI()
        else
            if canReward2 == true then
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.nsx then
                        G_dadian2("ac_nsx_task_2",math.floor((vo.task[2][1]-(vo.task[2][2]*vo.acCfg.taskList[2].value))/vo.acCfg.taskList[2].value))
                        acNsxVoApi:updateData(sData.data.nsx) 
                        FormatItem2(sData.data.nsx.reward, true, true)
                        self:updateUI()
                    end
                end
                socketHelper:nsx_task(2,realSwitchSubTab)
            else
                if self.parent then
                    self.parent:close()
                end
            end
        end
    end

    --显示抽奖历史的方法，基本上是copyG_addHistoryBtn2
    local function nsxAddHistoryBtn2(type,bkg,layerNum,sx,sy,lbTb,btnPic,btnNameStr,isShow)
        self.btnLab1=getlocal("ac_wqyf_btn1")
        self.btnLab2=getlocal("ac_wqyf_btn2")
        local lbTb={self.btnLab1,self.btnLab2}
        if base.harmonyversion~=1 and isShow==nil then
            return
        end
        local function historyHandler()
            -- 添加抽奖记录
            local function callback(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    local log = sData.data.report
                    if log==nil or log[1]==nil then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                        do return end
                    end
    
                    local function getNameStr(idx)
                        if idx==0 then
                            idx=1
                        elseif isShow~=nil and idx==10 then
                            idx=2
                        end
                        return lbTb[idx]
                    end
    
                    local record={}
                    if sData.data.report then
                        for k,v in pairs(sData.data.report) do
                            local desc=getNameStr(v[2])
                            if base.harmonyversion==1 then
                                desc=getlocal("sh_activity_yxclt_multi",{v[5] or v[2]})
                            end
                              reward={}
                              if v[4] then
                                table.insert(reward,FormatItem(v[4])[1])
                              end
                              local rd=FormatItem(v[3])
                            for m,n in pairs(rd) do
                                table.insert(reward,n)
                            end
                          local colorTb={nil,G_ColorYellowPro,nil}
                          table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                        end
                    end
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                    acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,layerNum+1,function()end,true,10)
                end
            end
            socketHelper:nsx_log(callback)
        end
        local imageName = "worldBtnadd.png"
        if btnPic then
            imageName = btnPic
        end
        local historyItem=GetButtonItem6(imageName,historyHandler)
        historyItem:setAnchorPoint(ccp(0,0))
        historyItem:setPosition(sx,sy)
    
        local historyBtn = CCMenu:createWithItem(historyItem)
        historyBtn:setTouchPriority(-(layerNum-1)*20-5)
        historyBtn:setScale(1)
        historyBtn:setPosition(0,0)
        bkg:addChild(historyBtn,2)
    
        local historyStr = getlocal("ac_Gqlh_log")
        if btnNameStr~=nil then
            historyStr = btnNameStr
        end
        local historyLb = GetTTFLabel(historyStr,G_getLS(20,16))
        historyLb:setAnchorPoint(ccp(0.5,1))
        historyLb:setPosition(sx,sy-historyItem:getContentSize().height*0.5+10)
        bkg:addChild(historyLb,2)
        historyLb:setColor(G_ColorGreen)
    end

    -- info  活动Banner 时间和弹出信息 以及和谐的提示文字
    local timeLb =G_addAcTime(cell, vo.st, vo.acEt-86400, ccp(G_SW/2, -135), {anchorCcp=ccp(0.5,1), type=0, fsize=22, fColor=G_attributeColor})
    if vo.appear == 2 then
        timeLb:setPosition(ccp(G_SW/2, -3))
    end
    timeLb:setColor(G_attributeColor)
    local infoLable = "ac_nsx_info"
    if vo.appear >= 2 then
        infoLable = "ac_nsx_c"..vo.appear.."_info"
    end
    
    local infoParamTb = {{nil},{nil},{nil},{nil},{vo.acCfg.rankLimit}}
    local infonum = 7
    if base.harmonyversion==1 then
        infonum = 7
        infoLable = "sh_ac_nsx_c"..vo.appear.."_info"
        infoParamTb = {{nil},{"微量资源箱"},{nil},{nil},{vo.acCfg.rankLimit}}
    end
    G_addInfoBtn(cell, self.layerNum, ccp(G_SW - 35, -40), infonum, infoLable,{touchNum=5, scale=1,paramTb=infoParamTb})

    --单抽和十连抽按钮及消耗 连抽次数在cfg中
    local lotteryCostNum
    local lotteryCostIcon
    local lotteryMulCostNum
    local lotteryMulCostIcon
    self.lotteryCostitem=0
    self.lotteryMulCostitem=0--0为钻石 1为刷子
    self.mulBtnEnable=true
    local lotteryBtnLb=getlocal("ac_nsx_lb19",{1})
    if vo.appear and vo.appear >= 2 then
        lotteryBtnLb=getlocal("ac_nsx_c"..vo.appear.."_lb19",{1})
    end
    if vo.nsx_p1<1 then
        lotteryCostNum=vo.acCfg.cost
        lotteryCostIcon="IconGold.png"
        lotteryMulCostNum=vo.acCfg.mulCost
        lotteryMulCostIcon="IconGold.png"
    elseif vo.nsx_p1<vo.acCfg.mul then
        lotteryCostNum=1
        lotteryCostIcon="acNsx_icon_p1.png"
        if vo.appear and vo.appear >= 2 then
            lotteryCostIcon="acNsx_icon_c"..vo.appear.."_p1.png"
        end
        lotteryMulCostNum=vo.acCfg.mulCost
        lotteryMulCostIcon="IconGold.png"
        self.lotteryCostitem=1
    else
        lotteryCostNum=1
        lotteryCostIcon="acNsx_icon_p1.png"
        lotteryMulCostNum=vo.acCfg.mul
        lotteryMulCostIcon="acNsx_icon_p1.png"
        if vo.appear and vo.appear >= 2 then
            lotteryCostIcon="acNsx_icon_c"..vo.appear.."_p1.png"
            lotteryMulCostIcon="acNsx_icon_c"..vo.appear.."_p1.png"
        end
        self.lotteryCostitem=1
        self.lotteryMulCostitem=1
    end
    if vo.f<vo.acCfg.freeDrawNum then
        self.mulBtnEnable=false
        lotteryCostNum=0
        lotteryCostIcon="acNsx_icon_p1.png"
        if vo.appear and vo.appear >= 2 then
            lotteryCostIcon="acNsx_icon_c"..vo.appear.."_p1.png"
        end
        lotteryBtnLb=getlocal("daily_lotto_tip_2")
    end


    self.mul=false

    local function nsxLottery()
        if vo.acEt - base.serverTime < 86400 then--如果已经到了领奖时间
            self.acInTime=false
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zlhk_endToReward"),30)
            self:updateUI()
        else
            self.mul=false
            self.selectMul=false
            self:getReward()
        end
    end
    local function nsxLotteryMul()
        if vo.acEt - base.serverTime < 86400 then--如果已经到了领奖时间
            self.acInTime=false
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zlhk_endToReward"),30)
            self:updateUI()
        else
            self.mul=true
            self.selectMul=true
            self:getReward()
        end
    end
    local lotteryBtn=G_addBtn(cell, self.layerNum, ccp(80,30+cellH-G_SH), lotteryBtnLb, "newUI_btn2.png", "newUI_btn2.png", nsxLottery, {anchorCcp=ccp(0,0), touchNum=1, scale=1.2,fsize=18,enabled = self.acInTime}) 
    if lotteryCostNum~=0 then
        local nsxCostIcon=G_addSp(lotteryBtn, ccp(G_getW(lotteryBtn)/2,G_getH(lotteryBtn)+10), lotteryCostIcon, {anchorCcp=ccp(1,0), scale=1})
        nsxCostIcon:setScale(25/G_getH(nsxCostIcon))
        G_addLb(lotteryBtn, ccp(G_getW(lotteryBtn)/2,G_getH(lotteryBtn)+10), getlocal("ac_docksupervisor_tab1_xiaohao",{lotteryCostNum}), G_getLS(20,16), {anchorCcp=ccp(0,0)})
    end
    
    local lotteryBtnStr=getlocal("ac_nsx_lb19",{vo.acCfg.mul})
    if vo.appear and vo.appear >= 2 then
        lotteryBtnStr=getlocal("ac_nsx_c"..vo.appear.."_lb19",{vo.acCfg.mul})
    end

    local lotteryBtnMul=G_addBtn(cell, self.layerNum, ccp(G_SW-80,30+cellH-G_SH), lotteryBtnStr, "newUI_btn2.png", "newUI_btn2.png", nsxLotteryMul, {anchorCcp=ccp(1,0), touchNum=1, scale=1.2,fsize=18,enabled = (self.mulBtnEnable and self.acInTime)}) 
    local nsxCostIcon2=G_addSp(lotteryBtnMul, ccp(G_getW(lotteryBtnMul)/2,G_getH(lotteryBtnMul)+10), lotteryMulCostIcon, {anchorCcp=ccp(1,0), scale=1})
    nsxCostIcon2:setScale(25/G_getH(nsxCostIcon2))
    G_addLb(lotteryBtnMul, ccp(G_getW(lotteryBtnMul)/2,G_getH(lotteryBtnMul)+10), getlocal("ac_docksupervisor_tab1_xiaohao",{lotteryMulCostNum}), G_getLS(20,16), {anchorCcp=ccp(0,0)})

    --累计充值钻石任务
    local nsxTask1=G_addSp(cell, ccp(G_SW/2-5,150+cellH-G_SH), "acNsx_tab1_task1Bkg.png", {anchorCcp=ccp(1,0), scale=1})
    local item1Bkg=G_addSp(nsxTask1, ccp(15,15), "iconBg_blue.png", {anchorCcp=ccp(0,0), scale=1})
    item1Bkg:setScale((G_getH(nsxTask1)-30)/G_getH(item1Bkg))
    local item1 = G_addItem(nsxTask1, self.layerNum, ccp(15,G_getH(nsxTask1)/2), G_getH(nsxTask1)-30, FormatItem(vo.acCfg.taskList[1].r)[1], {anchorCcp=ccp(0,0.5), touchNum=2, isShowNum=true})
    G_addWrapLb(nsxTask1, ccp(G_getH(nsxTask1)-8,G_getH(nsxTask1)-5), getlocal("activity_tyczsd_bottom_desc1",{vo.acCfg.taskList[1].value}), G_getLS(18,12),150, {anchorCcp=ccp(0,1)})
    G_addLb(nsxTask1, ccp(G_getW(nsxTask1)+40-70,G_getH(nsxTask1)-60), getlocal("ac_qgjz_lb15",{vo.task[1][1]-(vo.task[1][2]*vo.acCfg.taskList[1].value),vo.acCfg.taskList[1].value}), G_getLS(20,18), {anchorCcp=ccp(1,0)})
    G_addBtn(nsxTask1, self.layerNum, ccp(G_getW(nsxTask1)-10,10), btn1Lb, "newUI_btn1.png", "newUI_btn1.png", task1Reward, {anchorCcp=ccp(1,0), touchNum=1,enabled = self.acInTime, scale=0.8, fsize=G_getLS(22,16)/0.8}) 

    if base.harmonyversion==1 then
        G_addLb(cell, ccp(G_SW/2,150+cellH-G_SH+G_getH(nsxTask1)+20), getlocal("sh_ac_nsx_c"..vo.appear.."_tip1",{"微量资源箱"}), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
    end
    --展示奖励道具和抽奖历史
    local function nsxShowReward()
        local nsxRewardTb = acNsxShowReward:new(G_SW*4/5,G_SH*4/5)
        nsxRewardTb:init(self.layerNum+1,self.bgLayer)
    end
    G_addBtn(nsxTask1, self.layerNum, ccp(5,G_getH(nsxTask1)+10), nil, "ac_Nsx_img1.png", "ac_Nsx_img1.png", nsxShowReward, {anchorCcp=ccp(0,0), touchNum=1, scale=1}) 
    local btnHis=nsxAddHistoryBtn2(13, nsxTask1, self.layerNum, 5, G_getH(nsxTask1)+80, nil, "ac_Nsx_img2.png", "", true)

    --累计消费钻石任务
    local descStr = getlocal("ac_nsx_lb20",{vo.acCfg.taskList[2].value})
    if vo.appear and vo.appear > 1 then
        descStr = getlocal("ac_nsx_c"..vo.appear.."_lb20",{vo.acCfg.taskList[2].value}) 
    end
    local nsxTask2=G_addSp(cell, ccp(G_SW/2+5,150+cellH-G_SH), "acNsx_tab1_task2Bkg.png", {anchorCcp=ccp(0,0), scale=1, childNum=8})
    local item2Bkg=G_addSp(nsxTask2, ccp(15,15), "iconBg_blue.png", {anchorCcp=ccp(0,0), scale=1})
    item2Bkg:setScale((G_getH(nsxTask2)-30)/G_getH(item2Bkg))
    local item2 = G_addItem(nsxTask2, self.layerNum, ccp(15,G_getH(nsxTask2)/2), G_getH(nsxTask1)-30, FormatItem(vo.acCfg.taskList[2].r)[1], {anchorCcp=ccp(0,0.5), touchNum=2, isShowNum=true})
    G_addWrapLb(nsxTask2, ccp(G_getH(nsxTask2)-8,G_getH(nsxTask2)-5), descStr, G_getLS(18,12),150, {anchorCcp=ccp(0,1)})
    G_addLb(nsxTask2, ccp(G_getW(nsxTask2)+40-70,G_getH(nsxTask2)-60), getlocal("ac_qgjz_lb15",{vo.task[2][1]-(vo.task[2][2]*vo.acCfg.taskList[2].value),vo.acCfg.taskList[2].value}), G_getLS(20,18), {anchorCcp=ccp(1,0)})
    G_addBtn(nsxTask2, self.layerNum, ccp(G_getW(nsxTask2)-10,10), btn2Lb, "newUI_btn1.png", "newUI_btn1.png", task2Reward, {anchorCcp=ccp(1,0), touchNum=1,enabled = self.acInTime, scale=0.8, fsize=G_getLS(22,16)/0.8}) 

    --展示两种货币的数量
    local drawItem = FormatItem(vo.acCfg.drawProp)[1]
    drawItem.num = vo.nsx_p1
    local rankItem = FormatItem(vo.acCfg.rankProp)[1]
    rankItem.num = vo.nsx_p2
    local shopItem = FormatItem(vo.acCfg.shopProp)[1]
    shopItem.num = vo.nsx_p3
    local drawItemO = G_addItem(nsxTask2, self.layerNum, ccp(G_getW(nsxTask2)-50,G_getH(nsxTask1)+170), 60, drawItem, {anchorCcp=ccp(0.5,0), touchNum=2, isShowNum=false, childNum=8})
    local drawItemLb = G_addLb(nsxTask2, ccp(G_getW(nsxTask2)-50,G_getH(nsxTask1)+160), getlocal("alliance_email_content93",{vo.nsx_p1}), G_getLS(20,16), {anchorCcp=ccp(0.5,0), childNum=8})
    local rankItemO = G_addItem(nsxTask2, self.layerNum, ccp(G_getW(nsxTask2)-50,G_getH(nsxTask1)+30), 60, rankItem, {anchorCcp=ccp(0.5,0), touchNum=2, isShowNum=false, childNum=8})
    --G_addSp(nsxTask2, ccp(G_getW(nsxTask2)-50,G_getH(nsxTask1)+30), "acNsx_icon_p2.png", {anchorCcp=ccp(0.5,0), scale=1})
    local rankItemLb = G_addLb(nsxTask2, ccp(G_getW(nsxTask2)-50,G_getH(nsxTask1)+20), getlocal("alliance_email_content93",{vo.nsx_p2}), G_getLS(20,16), {anchorCcp=ccp(0.5,0), childNum=8})
    local shopItemO = G_addItem(nsxTask2, self.layerNum, ccp(G_getW(nsxTask2)-50,G_getH(nsxTask1)+100), 60, shopItem, {anchorCcp=ccp(0.5,0), touchNum=2, isShowNum=false, childNum=8})
    --G_addSp(nsxTask2, ccp(G_getW(nsxTask2)-50,G_getH(nsxTask1)+100), "acNsx_icon_p3.png", {anchorCcp=ccp(0.5,0), scale=1})
    local shopItemLb = G_addLb(nsxTask2, ccp(G_getW(nsxTask2)-50,G_getH(nsxTask1)+90), getlocal("alliance_email_content93",{vo.nsx_p3}), G_getLS(20,16), {anchorCcp=ccp(0.5,0), childNum=8})

    if vo.appear == 2 then
        nsxTask1:setPosition(ccp(G_SW/2-35,150+cellH-G_SH))
        nsxTask2:setPosition(ccp(G_SW/2+35,150+cellH-G_SH))
        item1Bkg:setVisible(false)
        item1:setVisible(false)
        item2Bkg:setVisible(false)
        item2:setVisible(false)
        rankItemO:setPosition(ccp(G_getW(nsxTask2),G_getH(nsxTask1)+30))
        shopItemO:setPosition(ccp(G_getW(nsxTask2),G_getH(nsxTask1)+100))
        drawItemO:setPosition(ccp(G_getW(nsxTask2),G_getH(nsxTask1)+175))
        rankItemLb:setPosition(ccp(G_getW(nsxTask2),G_getH(nsxTask1)+20))
        shopItemLb:setPosition(ccp(G_getW(nsxTask2),G_getH(nsxTask1)+90))
        drawItemLb:setPosition(ccp(G_getW(nsxTask2),G_getH(nsxTask1)+165))
        G_addLb(nsxTask1, ccp(40,5), getlocal("fireLand_bloodNum",{vo.acCfg.taskList[1].r.nsx[1].p1}), 20, {anchorCcp=ccp(0,0), childNum=8})
        G_addLb(nsxTask2, ccp(40,5), getlocal("fireLand_bloodNum",{vo.acCfg.taskList[2].r.nsx[1].p1}), 20, {anchorCcp=ccp(0,0), childNum=8})
        G_addSp(cell, ccp(G_SW,255+cellH-G_SH+30), "acNsx_tab1_itemBg.png", {anchorCcp=ccp(1,0), childNum=1})
        G_addSp(cell, ccp(G_SW,255+cellH-G_SH+105), "acNsx_tab1_itemBg.png", {anchorCcp=ccp(1,0), childNum=1})
        G_addSp(cell, ccp(G_SW,255+cellH-G_SH+180), "acNsx_tab1_itemBg.png", {anchorCcp=ccp(1,0), childNum=1})

        self.shipNode = CCNode:create()
        self.shipNode:setPosition(G_SW/2,200+cellH-G_SH)
        cell:addChild(self.shipNode)

        G_addSp(cell, ccp(G_SW/2,290+cellH-G_SH), "acNsx_tab1_wave.png", {anchorCcp=ccp(0.5,0.5), childNum=-1})

        self.shipPic = G_addSp(self.shipNode, ccp(0,0), "acNsx_tab1_ship.png", {anchorCcp=ccp(0.5,0)})
        
        local callFunc1=CCRotateBy:create(1.5/2,-2)
        local callFunc2=CCRotateBy:create(1.5/2,2)
        local callFunc3=CCRotateBy:create(1.5/2,2)
        local callFunc4=CCRotateBy:create(1.5/2,-2)
        local callFunc5=CCMoveBy:create(1.5/2,CCPointMake(0,-1))
        local callFunc6=CCMoveBy:create(1.5/2,CCPointMake(0,1))
        local callFunc7=CCMoveBy:create(1.5/2,CCPointMake(0,1))
        local callFunc8=CCMoveBy:create(1.5/2,CCPointMake(0,-1))
        local acArr=CCArray:create()
        acArr:addObject(callFunc1)
        acArr:addObject(callFunc2)
        acArr:addObject(callFunc3)
        acArr:addObject(callFunc4)
        local seq=CCSequence:create(acArr)
        local acArr1=CCArray:create()
        acArr1:addObject(callFunc5)
        acArr1:addObject(callFunc6)
        acArr1:addObject(callFunc7)
        acArr1:addObject(callFunc8)
        local seq1=CCSequence:create(acArr1)
        self.shipNode:runAction(CCRepeatForever:create(seq))
        self.shipNode:runAction(CCRepeatForever:create(seq1))
    end

end

function acNsxTab1:updateUI()
    local vo = acNsxVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.nsxTv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          --在此刷新
          if acNsxTab1:checkCanRefresh() == true then
            local recordPoint=self.nsxTv:getRecordPoint()
            self.nsxTv:reloadData()
            self.nsxTv:recoverToRecordPoint(recordPoint)
            --eventDispatcher:dispatchEvent("nsx.tab2.refresh")
            --eventDispatcher:dispatchEvent("nsx.tab3.refresh")
          end
        end
    end
end

function acNsxTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    eventDispatcher:removeEventListener("nsx.tab1.refresh",self.refreshListener)
    spriteController:removeTexture("public/acNsx/acNsxTiny/acNsx_tab1_bkg.jpg")
    spriteController:removeTexture("public/acNsx/acNsxC2/acNsx_c2_tab1_bkg.jpg")
    spriteController:removePlist("public/slotMachine2.plist")
    spriteController:removeTexture("public/slotMachine2.png")
    self.costLabel = nil
    self.rewardBtn = nil

    self.selectMul = nil
    self.mulSp = nil
    self.mulDesc = nil
    self.selectBtn = nil

    self.bar = nil -- 右侧把手
    self.bgLayer = nil -- 下方的背景

    self.turnSingleAreaH = nil
    self.turnNum = nil
  
    self.particleS = nil -- 粒子效果
    self.addParticlesTs = nil -- 添加粒子效果的时间
    self.state = nil

    self.spTb1=nil
    self.spTb2=nil
    self.spTb3=nil
    self.selectPositionY=nil
    self.spTb1Speed=nil
    self.spTb2Speed=nil
    self.spTb3Speed=nil
    self.moveDis=nil
    self.isStop1=nil
    self.isStop2=nil
    self.isStop3=nil
    self.moveDisNum=nil

    self.desTv = nil -- 面板上的说明信息
    self.metalSpTable = nil
    self.touchDialogBg = nil

    self.currentCanGetReward = nil
    self.lastMul = nil
    self=nil
end

function acNsxTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then--&&tv大小？
        return  CCSizeMake(380,self.turnSingleAreaH * self.turnNum)
    elseif fn=="tableCellAtIndex" then
        local vo=acNsxVoApi:getAcVo()
        local cell=CCTableViewCell:new()
        cell:autorelease()
    
        local pic = nil
        local picX = nil
        local totalH = self.turnSingleAreaH * self.turnNum
        local picY = totalH - self.turnSingleAreaH * 3 + 20
    
        for i=1,3 do
            local startId = acNsxVoApi:getLastResultByLine(i)--&&原获取上次抽奖结果。本活动不这样做，可以把值全赋0，id0对应问号图片。或使用问号图片遮蔽 播放动画时隐藏 或在fuwei中固定图片
            if startId == 1 then
              startId = 1
            end
    
            for id=1,self.turnNum do
              picY = self.tbP[id]--fuwei()中tbP中的坐标值直接打印这里的picY就可以获得了
              --if startId == self.turnNum then
                --pic = acNsxVoApi:getPicById(1)--&&根据id获取拉霸抽奖的图片
              --else
              pic = acNsxVoApi:getPicById(startId)
              --end
              local icon = CCSprite:createWithSpriteFrameName(pic)
            --   icon:setScale(100/G_getW(icon))
              picX = 5+(i-1) * 100
              if vo.appear == 2 then
                picX = 15+(i-1) * 88
              end
              icon:setAnchorPoint(ccp(0,0))
              icon:setPosition(ccp(picX, picY))
              cell:addChild(icon)

              
              self["spTb"..i][startId]={}
              self["spTb"..i][startId].id=startId
              self["spTb"..i][startId].sp=icon
    
              startId = startId + 1
              if startId > self.turnNum then
                startId = 1
              end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end

end

function acNsxTab1:iconFlicker(icon)--光圈特效？
    if newGuidMgr:isNewGuiding() then
      do return end
    end

    local m_iconScaleX,m_iconScaleY=1.2,1.2
    local pzFrameName="RotatingEffect1.png"--&&光圈特效
    local metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
    local pzArr=CCArray:create()
    for kk=1,20 do
        local nameStr="RotatingEffect"..kk..".png"--&&
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.1)
    local animate=CCAnimate:create(animation)
    metalSp:setAnchorPoint(ccp(0.5,0.5))
    if m_iconScaleX~=nil then
      metalSp:setScaleX(m_iconScaleX)
    end
    if m_iconScaleY~=nil then
      metalSp:setScaleY(m_iconScaleY)
    end
    metalSp:setPosition(getCenterPoint(icon))
    icon:addChild(metalSp)
    local repeatForever=CCRepeatForever:create(animate)
    metalSp:runAction(repeatForever)
    table.insert(self.metalSpTable,metalSp)
end

-- 删除所有的边框效果
function acNsxTab1:resetMetalSps()
    for k,v in pairs(self.metalSpTable) do
      if v ~= nil then
        v:stopAllActions()
        v:removeFromParentAndCleanup(true)
      end
    end
    self.metalSpTable = {}
end

--fasttick中移动图片的方法
function acNsxTab1:moveSp(tb)
    self.moveDis=self.moveDis+1
    for i=1,3 do--抽奖物品的图片
      if self.moveDis>self.moveDisNum and self["isStop"..i]==false then
        if self.moveDis%50==0 then
              self["spTb"..i.."Speed"]=self["spTb"..i.."Speed"]-1        
          if self["spTb"..i.."Speed"]<=1 then
              self["spTb"..i.."Speed"]=1
          end
        end
      end
    end
    
    
    for i=1,4 do
        local isx=self.moveDis%14
        if isx==0 then
          isx=14
        end
        
        self.lightTb[i]:setVisible(true)--火花特效,共4列
        self.lightTb[i]:initWithSpriteFrameName("acSlotMachine_lightEff"..(isx)..".png")
    end
  
    if self["spTb1Speed"]==0 then
        self.lightTb[1]:setVisible(false)
    end
    if self["spTb3Speed"]==0 then
        self.lightTb[4]:setVisible(false)
    end
    if self["spTb2Speed"]==0 then
        if self["spTb1Speed"]==0 then
            self.lightTb[2]:setVisible(false)
        elseif self["spTb3Speed"]==0 then
            self.lightTb[3]:setVisible(false)
        end
    end
    
  
    for i=1,3 do--&&可能是转动逻辑 过后要改
      for k,v in pairs(self["spTb"..i]) do
          v.sp:setPosition(ccp(v.sp:getPositionX(),v.sp:getPositionY()-self["spTb"..i.."Speed"]))
          if v.sp:getPositionY()<=-self.turnSingleAreaH/10 then -- 位置到最下面隐藏的位置后，需要把位置调到最上面
            local key = k+1
            if key==self.turnNum+1 then
              key=1
            end
            v.sp:setPosition(ccp(v.sp:getPositionX(),self["spTb"..i][key].sp:getPositionY()+self.turnSingleAreaH))
          end
          if self.moveDis>self.moveDisNum and v.id==tb[1][i] and v.sp:getPositionY()==self.selectPositionY and self["isStop"..i]== false then
             self["spTb"..i.."Speed"]=0
             self["isStop"..i]=true
             self:fuwei(v.id,self["spTb"..i])
          end
      end
    end
  
    if self["isStop1"]==true and self["isStop2"]==true and self["isStop3"]==true then
      self.state = 3
      --&&参照这个做神像动画self:playEff1()
    end
end

--转轮停下来之后的闪光特效
function acNsxTab1:playEff1()
    G_addOneEff(self.bgLayer, ccp(G_SW*0.5+5, G_SH-150), 9, "acSlotMachine_lEff",{delay=0.07,isblend=true,isOne=true})--&&
end
--神像特效
function acNsxTab1:playEff2()
    local vo=acNsxVoApi:getAcVo()
    if vo.appear == 1 then
        G_addOneEff(self.bgLayer, ccp(G_SW*0.5, G_SH-590), 9, "sx1_",{startIdx=0, scale=2,delay=0.07,isblend=true,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})--&&
    elseif vo.appear == 2 then
        G_addOneEff(self.bgLayer, ccp(G_SW*0.5+40, 396), 14, "ac_nsx_c2_ship_",{scale=1/0.8,delay=0.1,isblend=true,isOne=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}})--&&
    end
  --G_setBlendFunc(lightSp, GL_SRC_ALPHA, GL_ONE)
end

function acNsxTab1:fuwei(key,tb)--&&坐标应该要修改一下
    local tbP = self.tbP
    local sp1Key = key
  
    local sp1 = tolua.cast(tb[sp1Key].sp,"CCNode")
    sp1:setPosition(ccp(sp1:getPositionX(),tbP[1]))
  
    local sp2Key = key+1
    if sp2Key==self.turnNum+1 then
      sp2Key=1
    end
    local sp2 = tolua.cast(tb[sp2Key].sp,"CCNode")
    sp2:setPosition(ccp(sp2:getPositionX(),tbP[2]))
  
  
    local sp3Key = key-1
    if sp3Key==0 then
      sp3Key=self.turnNum
    end
    local sp3 = tolua.cast(tb[sp3Key].sp,"CCNode")
    sp3:setPosition(ccp(sp3:getPositionX(),tbP[3]))
end

function acNsxTab1:result(tb)
    self.spTb1Speed=0
    self.spTb2Speed=0
    self.spTb3Speed=0
    self.isStop1=true
    self.isStop2=true
    self.isStop3=true
    for i=1,3 do
      for k,v in pairs(self["spTb"..i]) do
        if v.id==tb[i] then
           v.sp:setPositionY(self.selectPositionY)
           self:fuwei(v.id, self["spTb"..i])
        end
      end
    end
    -- self:updateUI()
    self.parent:update()
end

function acNsxTab1:fastTick()
    if self.state == 2 then
          if self.playIds ~= nil then
            self:moveSp(self.playIds)
          end
    elseif self.state == 3 then
      self:stopPlayAnimation()
      self:result(self.playIds[1])
    end
end

function acNsxTab1:tick()
    --[[if self and self.particleS ~= nil and self.addParticlesTs and base.serverTime - self.addParticlesTs > 10 then
      self:removeParticles()
    end]]
end

function acNsxTab1:startPalyAnimation()
    self.spTb1Speed=math.random(5,10) 
    self.spTb2Speed=math.random(7,15)
    self.spTb3Speed=math.random(10,20)
    self.moveDis=0
    self.isStop1=false
    self.isStop2=false
    self.isStop3=false
    self.state = 2
    self.touchDialogBg:setIsSallow(true) -- 点击事件透下去
    
    --self.rewardBtn:setEnabled(false)
    --self.shBtn1:setEnabled(false)
    --self.bar:setEnabled(false)
    self:resetMetalSps()
end

function acNsxTab1:stopPlayAnimation()
    local vo=acNsxVoApi:getAcVo()
    self.state = 0
    --self.rewardBtn:setEnabled(true)
    --self.shBtn1:setEnabled(true)
    --self.bar:setEnabled(true)
    local getTable= self:resetData(self.playIds)
    self:aftetGetReward(getTable)
    acNsxVoApi:afterGameOver()
    self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
    for i=1,4 do
        self.lightTb[i]:setVisible(false)
    end
    if vo.appear == 2 then --航海日 停止动画时播放物品特效
        self:getRewardAnimation()
    end
end

function acNsxTab1:getRewardAnimation()
    G_addOneEff(self.bgLayer, ccp(G_SW*0.5, G_is5x(G_SH-600,G_SH-500)), 9, "ac_nsx_c2_glow_",{scale=1/0.8,delay=0.1,isblend=true,isOne=true,startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}})
end

-- 抽取奖励
function acNsxTab1:getReward()--&&放到抽奖按钮，多倍参数传进来 之后要加上使用道具抽奖的情况self.lotteryCostitem=0self.lotteryMulCostitem=0--0为钻石 1为刷子
    local vo=acNsxVoApi:getAcVo()
    self.state = 1
    local free = nil
    local num = nil
    local cost = nil
    if vo.f < vo.acCfg.freeDrawNum then
      free = 0
      num = 1
      cost = 0
    else
      free = 1
      if self.selectMul == true then
        if self.lotteryMulCostitem==1 then
            num = vo.acCfg.mul
            cost = 0
        else
            num = vo.acCfg.mul
            cost = vo.acCfg.mulCost
        end
      else
        if self.lotteryCostitem==1 then
            num = 1
            cost = 0
        else
            num = 1
            cost = vo.acCfg.cost
        end
      end
    end
    
    local function touchBuy()
      if free ~= nil and num ~= nil then
        local function getRawardCallback(fn,data)
          local ret,sData = base:checkServerData(data)
          if ret==true then
            -- 这里数据包了slotMachine和show两层，是为了防止每次后台返回数据，前台自动通过
            --base:formatPlayerData(data)这个方法同步数据时有不同数据用了同一个标识的情况
              if sData.data ~= nil and sData.data.nsx ~= nil and sData.data.nsx.show ~= nil and sData.data.nsx.f ~= nil then
                self.playIds = sData.data.nsx.show--这里是最终显示的结果
                local reward = sData.data.nsx.reward
                acNsxVoApi:updateLastResult(self.playIds)
                acNsxVoApi:updateData(sData.data.nsx)
                self:addRewardAndCostMoney(free,num,reward)
                self:startPalyAnimation()
                self:playEff2()
                self:getbuff(sData.data.nsx)
                if free == 1 then
                    G_dadian2("ac_nsx_lottery_"..num,1)
                end
              end
  
              self.addReward=nil
              if base.harmonyversion==1 and sData.data.nsx and sData.data.nsx.hReward then
                  self.addReward=FormatItem(sData.data.nsx.hReward[1])[1]
                  local rd=self.addReward
                  G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
              end

              if sData.data.tendertech then
                require("luascript/script/game/gamemodel/tender/tenderTechVoApi")
                tenderTechVoApi:formatData(sData.data.tendertech)
              end
          end
        end
        --self:playEff2()
        socketHelper:nsx_lottery(num,getRawardCallback)
      end
    end
  
    local function buyGems()
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
  
    if playerVo.gems<tonumber(cost) then--&&在这里增加使用道具购买的分支
        local num=tonumber(cost)-playerVo.gems
        local smallD=smallDialog:new()
        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(cost),playerVo.gems,num}),nil,self.layerNum+1)
    elseif tonumber(cost) > 0 then
        local smallD=smallDialog:new()
        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),self:getTipStr(),nil,self.layerNum+1)
    elseif tonumber(cost) == 0 then
        touchBuy()
    end
  
end

-- 后台返回结果之后马上扣除金币并且给予奖励
function acNsxTab1:addRewardAndCostMoney(free,num,reward)--&&reward中只有两种货币和抽奖所得道具

    local vo=acNsxVoApi:getAcVo()
    local aNum = 10 -- 是否加倍模式
    local aCost = 1 -- 花费的金币
  
    if free == 0 then -- 免费的
        aNum = 1
        aCost = 0
    elseif self.selectMul == true then
        if self.lotteryMulCostitem==1 then
            aCost = 0
        else
            aCost = vo.acCfg.mulCost
        end
    elseif self.selectMul == false then
        if self.lotteryCostitem==1 then
            aCost = 0
        else
            aCost = vo.acCfg.cost
        end
    end
    self.lastMul = aNum
    local data = self.playIds
    local getTable= self:resetData(data)
    local playerGem=playerVoApi:getGems()
    playerGem=playerGem - aCost
    playerVoApi:setGems(playerGem)
  
    self.currentCanGetReward = reward
end

-- 根据后台返回的结果{2，3，3}得到个数累加的格式gettable[i]中存放第i个抽奖图标的数量
function acNsxTab1:resetData(data)
    local getTable = {}
    for k,v in pairs(data[1]) do
      if getTable[tonumber(v)] == nil then
        getTable[tonumber(v)] = 1
      else
        getTable[tonumber(v)] = getTable[tonumber(v)] + 1
      end
    end
    return getTable
end

-- 处理后台得到返回抽取结构后前台的处理
function acNsxTab1:aftetGetReward(getTable)
    FormatItem2(self.currentCanGetReward, true, true,nil,self.bgLayer)
end

--&&在打开界面时调用，在初始化之前调用
function acNsxTab1:doUserHandler()
    self:initShenHe()
end

function acNsxTab1:initShenHe()--&&审核和谐相关
  --[[
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acSlotMachineCommonVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_feixutansuo_btn_lb0",{reward.name,1})
        self.btnLab11=getlocal("sh_active_slotMachine_btnLab_down",{1})
        -- self.btnLab2=getlocal("sh_feixutansuo_btn_lb0",{reward.name,10})
        -- self.btnLab22=getlocal("sh_active_slotMachine_btnLab_down",{10})

        
        self.tabStr = {"\n",getlocal("sh_activity_slotMachine_rule6"),"\n",getlocal("sh_activity_slotMachine_rule5",{reward.name}),"\n",getlocal("sh_activity_slotMachine_rule4"),"\n",getlocal("sh_activity_slotMachine_rule3",{reward.name}),"\n",getlocal("sh_activity_slotMachine_rule2",{reward.name}),"\n", getlocal("sh_activity_slotMachine_rule1",{reward.name}),"\n"}
    else
        self.btnLab1=""
        self.btnLab11=""
        -- self.btnLab2=""
        -- self.btnLab22=""
        self.tabStr = {"\n",getlocal("activity_slotMachineCommon_rule4",{acSlotMachineCommonVoApi:getCfgMul(),acSlotMachineCommonVoApi:getCfgMulCost(),acSlotMachineCommonVoApi:getCfgMul()}),"\n",getlocal("activity_slotMachine_rule3"),"\n",getlocal("activity_slotMachine_rule2"),"\n", getlocal("activity_slotMachine_rule1",{acSlotMachineCommonVoApi:getCfgFree()}),"\n"}
    end]]
end

--获取消费钻石时弹出的提示窗的提示文字
function acNsxTab1:getTipStr()
    local vo=acNsxVoApi:getAcVo()
    local cost = 0
    local mulnum=1
    if self.selectMul == true then
      cost = vo.acCfg.mulCost
      mulnum = vo.acCfg.mul
    else
      cost = vo.acCfg.cost
    end
    local tipStr=getlocal("activity_slotMachine_getTip",{cost})
    
    if base.harmonyversion==1 then
      
      tipStr=getlocal("sh_ac_nsx_c"..vo.appear.."_tip2",{cost,mulnum})
    end
    return tipStr
end

function acNsxTab1:updataShenHe(isFree)
  --[[
    if base.harmonyversion==1 then
        self.rewardBtn:setVisible(false)
        self.menuDesc1:setVisible(true)

        self.shBtn1:updata(isFree,0)
    else
        self.rewardBtn:setVisible(true)
        self.menuDesc1:setVisible(false)
    end]]
end

--检测是否抽取到全服buff，如果抽取到则进行广播
function acNsxTab1:getbuff(data)
    local buffGot = true
    for k,v in pairs(data.show) do
        buffGot = true
        for m,n in pairs(v) do
            if n ~= 3 then
                buffGot = false
                break
            end
        end
        if buffGot then
            break
        end
    end
    if buffGot then
        chatVoApi:sendUpdateMessage(157,data.buff.wbuff)
    end
end