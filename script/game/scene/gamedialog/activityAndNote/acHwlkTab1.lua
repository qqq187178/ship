acHwlkTab1=commonDialog:new()

function acHwlkTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acHwlkTab1:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acHwlkTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acHwlkTab1:buyItem()
    local vo = acHwlkVoApi:getAcVo()
    local cfg = vo.acCfg

    local function callFun()
        self:updateUI()
    end

    require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
    local td = acFhjtbGetDiceSD:new()
    local params = {layerNum = self.layerNum, titleStr = getlocal("tactical_getWay"), buyCallFun=callFun, width = 540, height = 500, dataTb={acType="hwlk", wayTb=cfg.getActive}}
    td:init(params)
end

function acHwlkTab1:initTableView()
    local vo = acHwlkVoApi:getAcVo()
    G_addSp_noPlist(self.bgLayer, "public/acHwlkBkg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
    local bannerSp = G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-150), "acHwlkBanner2.png", {anchorCcp=ccp(0.5,1), childNum=1})

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW*0.5, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=20})
    timeLb2:setColor(G_ColorWhite)

    local lvCfg = vo.acCfg.showRate
    local paramTb = {{}}
    for k,v in pairs(lvCfg) do
        table.insert(paramTb[1], v*100)
    end
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 6, "ac_hwlk_info",{touchNum=9, scale=1, paramTb=paramTb})

    G_addLabelView(bannerSp, self.layerNum, ccp(10, 10), CCSizeMake(G_getW(bannerSp)-20, 80), getlocal("ac_hwlk_desc"), {fontsize=G_getLS(20,16), anchorCcp=ccp(0, 0), touchNum=2, fColor=G_ColorBlue})
    
    local sy = G_SH-315
    local lbBkg = G_addSp(self.bgLayer, ccp(G_SW*0.5, sy+1), "acHwlkLbBkg2.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    self.chapterLb = G_addLb(lbBkg, G_getC(lbBkg), getlocal("ac_hwlk_btn_turn", {vo.curChapterId}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    local plusBtn = G_addSp(self.bgLayer, ccp(G_SW-10, sy), "newUI_plusBtn.png", {anchorCcp=ccp(1,0.5), childNum=1, layerNum=self.layerNum, touchNum=3, callFun=function() self:buyItem() end})
    local itemNumLb = G_addLb(self.bgLayer, ccp(G_SW-10-G_getW(plusBtn)-5, sy), vo.p1, 20, {anchorCcp=ccp(1,0.5)})
    local itemBkg = G_addSp(self.bgLayer, ccp(G_getPx(itemNumLb)-G_getW(itemNumLb), sy), "acHwlkP1.png", {anchorCcp=ccp(1,0.5), childNum=1, scale=0.4})
    self.itemNumLb = itemNumLb
    self.plusBtn=plusBtn
    self.itemBkg=itemBkg

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()
        print("mask")
        if self.paoSp then
            self.paoSp:stopAllActions()
        end
        if self.cellPanel then
            self.cellPanel:stopAllActions()
        end
        if self.bgLayer then
            self.bgLayer:stopAllActions()
        end
        FormatItem2(self.reward, true, true, nil, nil, nil, true)
        self:updateUI()
        self.touchDialogBg:setPositionX(99999)
    end);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-8)
    local rect1=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect1)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,8)
    self.touchDialogBg=touchDialogBg

    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        if (vo.p1<1 and tag==1) or (tag==2 and vo.p1<vo.acCfg.drawLimit) then
            self:buyItem()
            return
        end

        if acHwlkVoApi:getAcVo().cid==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hwlk_tab1_tips"),28)
            do return end
        end

        if acHwlkVoApi:getCellRewrdState(5, 5)==1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hwlk_tab1_tips2"),28)
            do return end
        end

        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.hwlk then
                    local oldGzTb = vo.gz
                    self.touchDialogBg:setPositionX(0)
                    acHwlkVoApi:updateData(sData.data.hwlk)
                    G_dadian2("acHwlk_tab1_"..tag, cookNum)

                    local iconBkgTb = {}
                    for k,v in pairs(oldGzTb) do
                        for k2,v2 in pairs(v) do
                            if vo.gz[k][k2]~=v2 then
                                table.insert(iconBkgTb, self.iconBkgTb[k.."_"..k2])
                            end
                        end
                    end
                    local reward={}
                    for _x,rdCfg in pairs(sData.data.hwlk.reward) do
                        local rdTb = FormatItem(rdCfg, true, true)
                        for _xx,rd in pairs(rdTb) do
                            table.insert(reward, rd)
                        end
                    end
                    self.reward = reward

                    if tag==1 or tag==3 then
                        self:playTenEff(iconBkgTb, true)
                    else
                        self:playTenEff(iconBkgTb)
                    end
                end
            end
        end

        socketHelper:hwlk_lottery(vo.f==0 and 1 or 0, tag==2 and vo.acCfg.drawLimit or 1, getRawardCallback)
    end

    local btnY = 120
    local btnLby = 3
    local btnItem1,btnLb1=GetButtonItem("acHwlkBtn1.png","acHwlkBtn1.png","acHwlkBtn1.png",btnClick,1,getlocal("ac_hwlk_btn_lb",{1}),18)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    btnLb1:setPositionY(G_getPy(btnLb1)+btnLby)
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,btnY))
    self.bgLayer:addChild(btn1)

    local goldIconAddH=18
    local goldIcon1 = CCSprite:createWithSpriteFrameName("acHwlkP1.png")
    goldIcon1:setScale(0.4)
    goldIcon1:setAnchorPoint(ccp(1,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2-15,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)
    self.goldIcon1 = goldIcon1

    local costLb1 = GetTTFLabel(1, 22)
    costLb1:setAnchorPoint(ccp(0,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2-10,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)
    self.costLb1=costLb1

    local btnItem2,btnLb2=GetButtonItem("acHwlkBtn2.png","acHwlkBtn2.png","acHwlkBtn2.png",btnClick,2,getlocal("ac_hwlk_btn_lb",{vo.acCfg.drawLimit}),20)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    btnLb2:setPositionY(G_getPy(btnLb2)+btnLby)
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,btnY))
    self.bgLayer:addChild(btn2)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("acHwlkP1.png")
    goldIcon2:setScale(0.4)
    goldIcon2:setAnchorPoint(ccp(1,0.5))
    goldIcon2:setPosition(btnItem2:getContentSize().width/2-15,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(vo.acCfg.drawLimit, 22)
    costLb2:setAnchorPoint(ccp(0,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2-10,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2)
    self.costLb2=costLb2

    local freeItem,btnLb3=GetButtonItem("acHwlkBtn3.png","acHwlkBtn3.png","acHwlkBtn3.png",btnClick,3,getlocal("activity_equipSearch_free_btn"),20)
    freeItem:setAnchorPoint(ccp(0.5,0))
    btnLb3:setPositionY(G_getPy(btnLb3)+btnLby)
    self.freeItem=freeItem
    local freeBtn=CCMenu:createWithItem(freeItem);
    freeBtn:setTouchPriority(-(self.layerNum-1)*20-4);
    freeBtn:setPosition(ccp(G_VisibleSizeWidth/2-150,btnY))
    self.bgLayer:addChild(freeBtn)

    --显示奖励预览
    local function touchReward()
        G_showReward5(self.layerNum+1, CCSizeMake(540, 500), "",vo.acCfg.p1,getlocal("ac_jjhd_award"), 4, {okBtnStr=getlocal("confirm"), showProNum=true, okFunc=function()end})
    end

    local awardBtn=GetButtonItem("common_btn_reward.png","common_btn_reward.png","common_btn_reward.png",touchReward,nil,"",25,11)
    awardBtn:setAnchorPoint(ccp(1,0))
    local awardMenu=CCMenu:createWithItem(awardBtn)
    awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    awardMenu:setPosition(ccp(G_SW-10,btnY+68))
    self.bgLayer:addChild(awardMenu)

    local function callRequest()
         -- 添加抽奖记录
        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                local function showNoRecord()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                end
                local log = sData.data.log
                if log==nil or log[1]==nil then
                    showNoRecord()
                    do return end
                end

                local record={}
                for k,v in pairs(log) do
                    local reward={}
                    for _x,rdCfg in pairs(v[2]) do
                        local rdTb = FormatItem(rdCfg, true, true)
                        for _xx,rd in pairs(rdTb) do
                            table.insert(reward, rd)
                        end
                    end
                    local color = {G_ColorWhite}
                    local titleS = v[1]==0 and getlocal("ac_hwlk_btn_lb0") or getlocal("ac_hwlk_btn_lb",{v[1]})

                    table.insert(record,{award=reward,desc=titleS,time=v[3],colorTb=color})
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:hwlk_getlog(callback)
    end

    local heroInfoItem = GetButtonItem("ac_common_img2.png","ac_common_img2.png","ac_common_img2.png",callRequest,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(10,btnY+68))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local paoChildNum = 19
    if G_isIPad(true, false) then
        local btnY = 20
        awardMenu:setPosition(G_SW-10,btnY)
        heroMenu:setPosition(10,btnY)
        freeBtn:setPosition(G_VisibleSizeWidth/2-150,btnY)
        btn1:setPosition(G_VisibleSizeWidth/2-150,btnY)
        btn2:setPosition(G_VisibleSizeWidth/2+150,btnY)
        paoChildNum=2
    end
    self.paoSp = G_addSp(self.bgLayer, ccp(G_SW*0.5, 0), "acHwlk_pao4.png", {anchorCcp=ccp(0.5,0), childNum=paoChildNum})

    self:updataCellPanel()
end

function acHwlkTab1:updataCellPanel()
    local vo = acHwlkVoApi:getAcVo()

    if self.cellPanel then
        self.cellPanel:removeFromParentAndCleanup(true)
        self.cellPanel = nil
    end
    self.cellPanel=G_addScale9Sp(self.bgLayer, ccp(0,G_SH), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(G_SW,G_SH), {anchorCcp=ccp(0,1), childNum=2, opacity=0} )

    -- self.cellPanel = CCNode:create()
    -- self.cellPanel:setContentSize(CCSizeMake(G_SW,G_SH))
    -- self.cellPanel:setPosition(0,G_SH)
    -- self.cellPanel:setAnchorPoint(ccp(0,1))
    -- self.bgLayer:addc

    local rdPanel = CCNode:create()
    rdPanel:setContentSize(CCSizeMake(G_SW,4*112))
    rdPanel:setPosition(0,0)
    rdPanel:setAnchorPoint(ccp(0,0))

    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(G_SW,4*112))
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setPosition(0,G_SH-270-4.5*112)
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(G_SW,4*112),1,1)
    clipper:setStencil(stencil) --遮罩
    clipper:addChild(rdPanel)
    self.cellPanel:addChild(clipper)

    -- local clipper=CCClippingNode:create()
    -- clipper:setContentSize(CCSizeMake(G_SW,5*112))
    -- clipper:setAnchorPoint(ccp(0,1))
    -- clipper:setPosition(0,G_SH-270-112*0.5)
    -- local stencil=CCDrawNode:getAPolygon(CCSizeMake(G_SW,5*112),1,1)
    -- clipper:setStencil(stencil) --遮罩
    -- clipper:addChild(self.cellPanel)
    -- self.bgLayer:addChild(clipper)

    local function selectItemFun()
        local rdTb = {}
        for k,v in pairs(vo.acCfg.choose) do
            table.insert(rdTb, FormatItem(v)[1])
        end
        local td = acHwlkSelectSD:new()
        local params = {layerNum = self.layerNum+1, titleStr = getlocal("ac_zzjx_lb6"), width = 538, height = 550, selectCallBack=function(selectIdx)
            if selectIdx>0 then
                local function getRawardCallback(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.hwlk then
                            acHwlkVoApi:updateData(sData.data.hwlk)
                            self:updateUI()
                        end
                    end
                end
                socketHelper:hwlk_select(selectIdx, getRawardCallback)
            end
        end, canSelectTb=rdTb, jpgBg=true}
        td:init(params)
    end
    -- local iconBkgW = 114
    self.planeTb = {}
    self.iconBkgTb = {}
    local rewardBkgTb = {}
    for i=1,5 do
        for j=1,5 do
            local cellIdx = (i-1)*5+j
            local sx = -20 + i*114
            local sy = G_SH-270-j*112
            local state = acHwlkVoApi:getCellRewrdState(i, j)
            if i<=4 and j<=4 then
                local iconBkg = G_addSp(rdPanel, ccp(sx, (4.5-j)*112), "acHwlkRewardBkg.png", {anchorCcp=ccp(0.5,0.5)})
                iconBkg:setOpacity(0)
                self.iconBkgTb[j.."_"..i]=iconBkg
                local openState = vo.gz and vo.gz[j][i]+1 or 1
                local iconSp=G_addSp(iconBkg, G_getC(iconBkg), "acHwlkPlane"..openState..".png", {anchorCcp=ccp(0.5,0.5), tag=123})
                if j==4 then
                    G_addSp(self.cellPanel, ccp(sx, sy-0.5*112), "acHwlkArrowDown.png", {anchorCcp=ccp(0.5,0), childNum=19})
                end
                if i==4 then
                    G_addSp(self.cellPanel, ccp(sx+G_getW(iconBkg)*0.5, sy), "acHwlkArrowRight.png", {anchorCcp=ccp(0.5,0.5), childNum=19})
                end
            else
                local iconBkg = G_addSp(self.cellPanel, ccp(sx, sy), "acHwlkRewardBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=20})
                table.insert(rewardBkgTb, iconBkg)
                if i==5 and j==5 then
                    if vo.cid==nil or vo.cid<1 then
                        G_addSp(iconBkg, G_getC(iconBkg), "acHwlkPlus.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=3, callFun=function()
                            selectItemFun()
                        end})
                    else
                        local taskRd = FormatItem(vo.acCfg.choose[vo.cid])[1]
                        local iconSp=G_addItem(iconBkg, self.layerNum, ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+3), 80, taskRd, {anchorCcp=ccp(0.5,0.5), touchNum=3, isShowNum=true})

                        G_addSp(iconBkg, ccp(G_getW(iconBkg), G_getH(iconBkg)), "acHwlkRefreshBtn.png", {anchorCcp=ccp(1, 1), layerNum=self.layerNum, touchNum=5, callFun=function()
                            selectItemFun()
                        end})
                    end
                else
                    local rdIdx = acHwlkVoApi:getBigRewardIdx(i, j)
                    local taskRd = FormatItem(vo.acCfg.awardList[rdIdx].r)[1]
                    local iconSp=G_addItem(iconBkg, self.layerNum, ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+3), 80, taskRd, {anchorCcp=ccp(0.5,0.5), touchNum=3, isShowNum=true})
                end
                if state==0 then
                    -- 已领取
                    -- G_addScale9Sp(iconBkg,ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+3),"BlackAlphaBg.png",CCRect(0.5,0.5),CCSizeMake(itemW,itemW),{anchorCcp=ccp(0.5,0.5),childNum=6})
                    G_addSp(iconBkg,ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+3),"acHwlkRewardGou.png",{anchorCcp=ccp(0.5,0.5),childNum=7})
                elseif state==1 then
                    -- 可领取
                    local drawSp = G_addSp(iconBkg, ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+3),"acHwlkSelect.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=function()
                        local function requestCallBack(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true and sData.data then
                                if sData and sData.data and sData.data.hwlk then
                                    self.touchDialogBg:setPositionX(0)
                                    local oldChapterId = vo.curChapterId
                                    acHwlkVoApi:updateData(sData.data.hwlk)
                                    local iconBkgTb = {}
                                    for k,v in pairs(vo.gz) do
                                        for k2,v2 in pairs(v) do
                                            if v2==1 then
                                                table.insert(iconBkgTb, self.iconBkgTb[k.."_"..k2])
                                            end
                                        end
                                    end
                                    local rdTb = FormatItem(sData.data.hwlk.reward[1])
                                    if sData.data.hwlk.reward[2] then
                                        local rdTb2 = FormatItem(sData.data.hwlk.reward[2])
                                        for k,v in pairs(rdTb2) do
                                            table.insert(rdTb, 1, v)
                                        end
                                    end
                                    FormatItem2(rdTb, true, true, nil, nil, nil, true)
                                    if self.oldChapterId~=vo.curChapterId then
                                        for k,v in pairs(rewardBkgTb) do
                                            local sp = tolua.cast(v:getChildByTag(88),"CCSprite")
                                            if sp then
                                                sp:removeFromParentAndCleanup(true)
                                                G_addSp(v,ccp(G_getW(v)*0.5, G_getH(v)*0.5+3),"acHwlkRewardGou.png",{anchorCcp=ccp(0.5,0.5),childNum=7})
                                            end
                                        end
                                    end
                                    local function closeFun()
                                        if oldChapterId~=vo.curChapterId then
                                            local reward={}
                                            for _x,rdCfg in pairs(sData.data.hwlk.flowClient) do
                                                local rdTb = FormatItem(rdCfg, true, true)
                                                for _xx,rd in pairs(rdTb) do
                                                    table.insert(reward, rd)
                                                end
                                            end
                                            self.reward = reward
                                            self:nextEffFun(iconBkgTb)
                                        else
                                            self.touchDialogBg:setPositionX(9999)
                                            self:updateUI()
                                        end
                                    end
                                    G_showReward5(self.layerNum+1, CCSizeMake(540, 500), "", rdTb, getlocal("ac_bsky_get_title"), 4, {closeCallBack=closeFun, okBtnStr=getlocal("confirm"), showProNum=true, noFormat=true, okFunc=closeFun})
                                end
                            end
                        end
                        socketHelper:hwlk_receive(requestCallBack)
                    end, opacity=1})
                    drawSp:setScale(100/G_getW(drawSp))
                    G_addOneEff(iconBkg, ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+3), 10, "acHwlk_draw", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=2, isblend=false, tag=88})
                end
            end
        end
    end
end

function acHwlkTab1:checkCost()
    local vo=acHwlkVoApi:getAcVo()
    local goldNum1=1
    local goldNum2=vo.acCfg.drawLimit
    local haveCost = vo.p1
    self.itemNumLb:setString(vo.p1)
    self.itemBkg:setPositionX(G_getPx(self.itemNumLb)-G_getW(self.itemNumLb))
    if self.goldIcon1 then
        self.goldIcon1:setVisible(true)
        self.costLb1:setVisible(true)
    end
    if vo.f==nil or vo.f==0 then
        if self.goldIcon1 then
            self.goldIcon1:setVisible(false)
            self.costLb1:setVisible(false)
        end
        if self.freeItem then
            self.freeItem:setVisible(true)
            self.freeItem:setEnabled(true)
        end
        if self.btnItem1 then
            self.btnItem1:setEnabled(false)
            self.btnItem1:setVisible(false)
        end
        if self.btnItem2 then
            self.btnItem2:setEnabled(false)
        end
    else
        if self.freeItem then
            self.freeItem:setEnabled(false)
            self.freeItem:setVisible(false)
        end
        
        if self.btnItem1 then
            self.btnItem1:setEnabled(true)
            self.btnItem1:setVisible(true)
        end
        if self.btnItem2 then
            self.btnItem2:setEnabled(true)
        end

        if self.costLb1 then
            if goldNum1>haveCost then
                self.costLb1:setColor(G_ColorRed)
            else
                self.costLb1:setColor(G_ColorWhite)
            end
        end
        
    end

    if self.costLb2 then
        if goldNum2<=haveCost then
            self.costLb2:setColor(G_ColorWhite)
        else
            self.costLb2:setColor(G_ColorRed)
        end
    end
end

function acHwlkTab1:paoEff(speed, callFun)
    G_addOneEff(self.paoSp, ccp(0,0), 4, "acHwlk_pao", {anchorCcp=ccp(0,0), delay = 0.1*speed, childNum=2, isOne=true, isblend=false})

    E_dealyFun(self.paoSp, 0.2*speed, function()
        G_addOneEff(self.paoSp, ccp(G_getW(self.paoSp)*0.5,150), 7, "acHwlk_fire", {anchorCcp=ccp(0.5,0), delay = 0.1*speed, childNum=3, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        E_dealyFun(self.paoSp, 0.1*speed, function()
            if callFun then
                callFun()
            end
        end)
    end)
end

function acHwlkTab1:boomEff(speed, iconBkgTb)
    E_dealyFun(self.paoSp, 0.4*speed, function()
        self.paoSp:setOpacity(255)
        for k,iconBkg in pairs(iconBkgTb) do
            E_dealyFun(self.paoSp, 0.1*k, function()
                tolua.cast(iconBkg:getChildByTag(123),"CCSprite"):removeFromParentAndCleanup(true)
                G_addSp(iconBkg, G_getC(iconBkg), "acHwlkPlane2.png", {anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(iconBkg, G_getC(iconBkg), 10, "acHwlk_boom", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=3, isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                if k==#iconBkgTb then
                    E_dealyFun(self.paoSp, 1, function()
                        FormatItem2(self.reward, true, true, nil, nil, nil, true)
                        self.reward = {}
                        self:updateUI()
                        self.touchDialogBg:setPositionX(99999)
                    end)
                end
            end)
        end
    end)
end

function acHwlkTab1:playTenEff(iconBkgTb, isOne)
    self.paoSp:setOpacity(0)
    local speed = isOne and 1 or 0.5
    if isOne then
        self:paoEff(speed)
        self:boomEff(speed, iconBkgTb)
    else
        self:paoEff(speed, function()
            self:paoEff(speed, function()
                self:paoEff(speed)
                self:boomEff(speed, iconBkgTb)
            end)    
        end)
    end
    
end

function acHwlkTab1:nextEffFun(iconBkgTb)
    for k,iconBkg in pairs(self.iconBkgTb) do
        tolua.cast(iconBkg:getChildByTag(123),"CCSprite"):removeFromParentAndCleanup(true)
        G_addSp(iconBkg, ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+112*5), "acHwlkPlane1.png", {anchorCcp=ccp(0.5,0.5), tag=123})
        G_addSp(iconBkg, G_getC(iconBkg), "acHwlkPlane2.png", {anchorCcp=ccp(0.5,0.5), tag=124})
        E_moveTo(iconBkg, ccp(G_getPx(iconBkg), G_getPy(iconBkg)-112*5), 2)
    end

    E_dealyFun(self.bgLayer, 2, function()
        for k,iconBkg in pairs(self.iconBkgTb) do
            tolua.cast(iconBkg:getChildByTag(124),"CCSprite"):removeFromParentAndCleanup(true)
            tolua.cast(iconBkg:getChildByTag(123),"CCSprite"):setPosition(G_getC(iconBkg))
            iconBkg:setPositionY(G_getPy(iconBkg)+112*5)
        end
        if #iconBkgTb>0 then
            self:playTenEff(iconBkgTb)
        else
            self.reward = {}
            self:updateUI()
            self.touchDialogBg:setPositionX(99999)
        end
    end)
    
    local nextSp = G_addOneEff(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), 20, "acHwlk_next1", {anchorCcp=ccp(0.5,0.5), delay = 0.1, childNum=100, isOne=true, isblend=false})
    G_addLb(nextSp, G_getC(nextSp), getlocal("ac_hwlk_tab1_next"), G_getLS(28, 22), {anchorCcp=ccp(0.5,0.5), isBold=true})
end

function acHwlkTab1:updateUI()
    local acVo = acHwlkVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            self:checkCost()
            self:updataCellPanel()
            self.paoSp:setOpacity(255)
            if self.itemNumLb then
                self.itemNumLb:setString(acVo.p1)
                self.itemBkg:setPositionX(G_getPx(self.itemNumLb)-G_getW(self.itemNumLb))
            end
            if self.chapterLb then
                self.chapterLb:setString(getlocal("ac_hwlk_btn_turn", {acVo.curChapterId}))
            end
        end
    end
end





