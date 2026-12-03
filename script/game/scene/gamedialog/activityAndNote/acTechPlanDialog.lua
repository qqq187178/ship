acTechPlanDialog = {}

function acTechPlanDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil

    G_ap("public/techPlan")
    G_ap("public/acDljj/acDljj")
    return nc
end 

-- function acTechPlanDialog:showDialog(layerNum)
    
-- end

function acTechPlanDialog:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH-80-140))
    self.layerNum=layerNum
    self.parent=parent

    local function getTechDataCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.alien then
                alienTechVoApi:setTechData(sData.data.alien)
                acTechPlanVoApi:updateData(sData.data.alien)
                alienTechVoApi:getTreeCfg(true)
                alienTechVoApi:setFlag(1)
                -- local td = acTechPlanDialog:new()
                -- local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_techPlan_title"),true,layerNum + 1)
                -- sceneGame:addChild(dialog,layerNum)
                self:initTableView()

            end
        end
    end
    socketHelper:alienGet(getTechDataCallback)
    
    return self.bgLayer
end

function acTechPlanDialog:initTableView()
    local vo = acTechPlanVoApi:getAcVo()
    local bannerSp = G_addSp(self.bgLayer,ccp(G_SW*0.5,G_SH-240),"techPlane_banner.png",{anchorCcp=ccp(0.5,1)})
    G_addOneEff(bannerSp, ccp(G_getW(bannerSp)*0.5+57, G_getH(bannerSp)*0.5-6), 10, "techPlane_banner_eff", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5,0.5), childNum=1})

    local maskSp1 = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-220), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_getH(bannerSp)+66), {anchorCcp=ccp(0.5, 1), childNum = 2})
    maskSp1:setOpacity(1)
    maskSp1:setTouchPriority(-(self.layerNum - 1) * 20 - 7)

    local lb1 = G_addLb(self.bgLayer,ccp(36,G_SH-320),getlocal("ac_techPlane_lb1"),G_getLS(24,18),{anchorCcp=ccp(0,0),isBold=true})

    local blStr = ""..techPlanCfg.show
    self.numPicParent1 = CCNode:create()
    self.bgLayer:addChild(self.numPicParent1,3)
    local initX = G_getPx(lb1) + G_getW(lb1) + 5
    for i=1,#blStr do
        G_addSp(self.numPicParent1,ccp(initX,G_SH-320),"ac_dljj_num_"..string.sub(blStr,i,i)..".png",{anchorCcp=ccp(0,0), scale=2})
        initX = initX+50
    end
    G_addLb(self.bgLayer,ccp(initX,G_SH-320),getlocal("ac_techPlane_lb2"),G_getLS(24,18),{anchorCcp=ccp(0,0),isBold=true})

    G_addWrapLb(self.bgLayer,ccp(220,G_SH-330),getlocal("ac_techPlane_desc"),G_getLS(20,18),260,{anchorCcp=ccp(0,1)})

    local infoBtn,infoMenu = G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, G_SH-280), 2, "ac_techPlane_info")
    infoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 8)

    -- tabBtn
    self.tabIdx=1
    self.tabTb = {}
    local function clkTabFun(a, b, tag)
        print(a, b, tag)
        self.tabIdx = tonumber(tag)
        for i=1,4 do
            self.tabTb[i][2]:setVisible(self.tabIdx==i)
            self.tabTb[i][1]:setVisible(self.tabIdx~=i)
        end
        self:updateUI()
    end
    local tabPosTb = {ccp(211,103), ccp(139,52), ccp(70,103), ccp(140,154)}
    for i=1,4 do
        local sp1 = G_addSp(bannerSp, tabPosTb[i], "techPlane_btn00.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, layerNum=self.layerNum, touchNum=8, callFun=clkTabFun, tag=i})
        local sp2 = G_addSp(bannerSp, tabPosTb[i], "techPlane_btn0.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
        G_addSp(sp1, G_getC(sp1), "techPlane_btn"..i..i..".png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
        G_addSp(sp2, G_getC(sp2), "techPlane_btn"..i..".png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
        sp2:setVisible(self.tabIdx==i)
        sp1:setVisible(self.tabIdx~=i)
        table.insert(self.tabTb, {sp1, sp2})
    end

    -- pay btn
    local payIdx = G_isGermony() and techPlanCfg.rechargeGM or techPlanCfg.rechargeCN
    local function buyFun()
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            local function callBack()
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    G_closeAllCommonDialog()
                end
            end
            local parStr=zgmatchCfg.techPlan+payIdx-1
            socketHelper:acPay_test("techPlan", parStr, callBack)
            ----- 直购测试接口 --------
        else
            local parStr=(zgmatchCfg.techPlan+payIdx-1)
            G_gotoPay(payIdx,parStr,self.layerNum)
        end
        G_closeAllCommonDialog()
    end

    if vo.vip==nil or vo.vip~=1 then
        local leftBuyStr=G_getMoneyName2(payIdx)
        local btn,xx,lb = G_addBtn(bannerSp,self.layerNum,ccp(G_SW-150, 36),leftBuyStr,"newUI_btn8.png","newUI_btn8.png",buyFun,{anchorCcp=ccp(0.5,0.5), touchNum=8, scale=0.7})
        lb:setFontSize(28)
        G_addWrapLb(bannerSp, ccp(G_SW-150, 80), getlocal("ac_techPlane_payBtn_desc"), G_getLS(20,18), 260, {anchorCcp=ccp(0.5,0.5), lbType="center"})
        local addVipLb=G_addLb(bannerSp, ccp(G_SW-260, 36), G_isGermony() and techPlanCfg.vipGM or techPlanCfg.vipCN, 20, {anchorCcp=ccp(1,0.5)})
        local vipSp=G_addSp(bannerSp, ccp(G_getPx(addVipLb)-G_getW(addVipLb), 36), "vipPoint.png" , {anchorCcp=ccp(1, 0.5), scale=0.4})
    end

    -- titleBkg
    local sy = G_getPy(bannerSp) - G_getH(bannerSp) -5
    local titleSp1 = G_addSp(self.bgLayer, ccp(10,sy), "techPlane_titleBkg1.png", {anchorCcp=ccp(0, 1)})
    G_addWrapLb(titleSp1, G_getC(titleSp1), getlocal("ac_techPlane_title1"), G_getLS(20,18), G_getW(titleSp1)-10, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    local titleSp2 = G_addSp(self.bgLayer, ccp(10+G_getW(titleSp1)+10,sy), "techPlane_titleBkg2.png", {anchorCcp=ccp(0, 1)})
    G_addWrapLb(titleSp2, G_getC(titleSp2), getlocal("ac_techPlane_title2"), G_getLS(20,18), G_getW(titleSp1)-10, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    local titleSp3 = G_addSp(self.bgLayer, ccp(G_getPx(titleSp2)+G_getW(titleSp2)+5,sy), "techPlane_titleBkg3.png", {anchorCcp=ccp(0, 1)})
    G_addWrapLb(titleSp3, G_getC(titleSp3), getlocal("ac_techPlane_title3"), G_getLS(20,18), G_getW(titleSp1)-10, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    sy = sy -G_getH(titleSp3)-5
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end

    self.rewardList = techPlanCfg.shopList[self.tabIdx]
    self.rewardTv = G_addTv(self.bgLayer,ccp(0,0),self.layerNum,CCSizeMake(G_SW,sy-10),callFun,callFun2,110*#self.rewardList,1,{anchorCcp=ccp(0,0)})
    self.rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
end

function acTechPlanDialog:tick()
    
end

function acTechPlanDialog:tvHandler(cell,idx,cellH)
    local sy = cellH
    for curIdx,v in pairs(self.rewardList) do
        local vo = acTechPlanVoApi:getAcVo()
        local preCfg = techPlanCfg.shopList[self.tabIdx][curIdx-1] or {points=0}
        local cfg = techPlanCfg.shopList[self.tabIdx][curIdx]
        local isVip = vo.vip and vo.vip==1 or false
        local info = vo.preward[self.tabIdx]  or {{}, {}}
        local curLv = acTechPlanVoApi:getTotalLv(self.tabIdx)
        local drawState1 = 0 --0未达到 1可领取 2已领取
        local drawState2 = 0 --0未达到 1可领取 2已领取
        if cfg.points<=curLv then
            drawState1 = 1
            drawState2 = 1
        end
        for k,v in pairs(info[1]) do
            if v==curIdx then
                drawState1 = 2
            end
        end
        for k,v in pairs(info[2]) do
            if v==curIdx then
                drawState2 = 2
            end
        end

        -- left
        local bkgSp_left = G_addSp(cell, ccp(10,sy), cfg.points>curLv and "techPlane_cellBkg00.png" or "techPlane_cellBkg0.png", {anchorCcp=ccp(0, 1)})
        G_addLb(bkgSp_left, G_getC(bkgSp_left), math.min(curLv,cfg.points).."/"..cfg.points, 24, {anchorCcp=ccp(0.5,0.5)})
        if cfg.points>curLv then
            G_addScale9Sp(bkgSp_left, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(bkgSp_left), G_getH(bkgSp_left)), {anchorCcp=ccp(0, 0), childNum = 8})
        end

        local function getTechDataCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.alien then
                    FormatItem2(sData.data.reward, true, true)
                    alienTechVoApi:setTechData(sData.data.alien)
                    acTechPlanVoApi:updateData(sData.data.alien)
                    self:updateUI()
                end
            end
        end

        -- pro
            G_addSp(cell, ccp(10+G_getW(bkgSp_left)+3, sy-G_getH(bkgSp_left)*0.5), cfg.points>curLv and "techPlane_proHubBkg.png" or "techPlane_proHub.png", {anchorCcp=ccp(0.5, 0.5), childNum=10})
            -- if curIdx<#self.rewardList then
                G_addSp(cell, ccp(10+G_getW(bkgSp_left)+3, sy), "techPlane_proBkg.png", {anchorCcp=ccp(0.5, 1), childNum=8})
                local scaleY = (curLv-preCfg.points)/(cfg.points-preCfg.points)
                G_addSp(cell, ccp(10+G_getW(bkgSp_left)+3, sy), "techPlane_pro.png", {anchorCcp=ccp(0.5, 1), childNum=9, scaleY=math.max(0, math.min(1, scaleY))})
            -- end

        -- mid
        local function drawRewardFun1(a,b,tag)
            print("mid..", a, b, tag)
            local type = tonumber(self.tabIdx)
            if type==3 then
                type=4
            elseif type==4 then
                type=8
            end
            socketHelper:plan_reward(tag, type, 0, getTechDataCallback)
        end
        local bkgSp_mid = G_addSp(cell, ccp(10+G_getW(bkgSp_left)+10,sy), cfg.points>curLv and "techPlane_cellBkg11.png" or "techPlane_cellBkg1.png", {anchorCcp=ccp(0, 1)})

        local iconPosTb = {ccp(G_getW(bkgSp_mid)*0.5-50, G_getH(bkgSp_mid)*0.5), ccp(G_getW(bkgSp_mid)*0.5+50, G_getH(bkgSp_mid)*0.5)}
        local rdTb = FormatItem(cfg.r1, true, true)
        for k,v in pairs(rdTb) do
            G_addItem(bkgSp_mid, self.layerNum, iconPosTb[k], 80, v, {anchorCcp=ccp(0.5,0.5), touchNum=4, isShowNum=true})
        end
        if drawState1==2 then
            G_addSp(bkgSp_mid, ccp(G_getW(bkgSp_mid)-5,5), "techPlane_gou.png", {anchorCcp=ccp(1, 0)})
        elseif drawState1==1 then
            G_addSp(bkgSp_mid, ccp(0,0), "techPlane_cellBkg11.png", {anchorCcp=ccp(0,0), childNum=6, layerNum=self.layerNum, touchNum=5, callFun=drawRewardFun1, tag=curIdx, opacity=0})
            G_addOneEff(bkgSp_mid, getCenterPoint(bkgSp_mid), 10, "techPlane_draw_eff", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=5})
        else
            G_addScale9Sp(bkgSp_mid, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(bkgSp_mid), G_getH(bkgSp_mid)), {anchorCcp=ccp(0, 0), childNum = 8})
        end

        -- right
        local function drawRewardFun2(a,b,tag)
            print("right..", a, b, tag)
            local type = tonumber(self.tabIdx)
            if type==3 then
                type=4
            elseif type==4 then
                type=8
            end
            socketHelper:plan_reward(tag, type, 1, getTechDataCallback)
        end
        local bkgSp_right = G_addSp(cell, ccp(G_getPx(bkgSp_mid)+G_getW(bkgSp_mid)+5,sy), cfg.points>curLv and "techPlane_cellBkg22.png" or "techPlane_cellBkg2.png", {anchorCcp=ccp(0, 1)})
        local rdTb = FormatItem(cfg.r2, true, true)
        for k,v in pairs(rdTb) do
            G_addItem(bkgSp_right, self.layerNum, iconPosTb[k], 80, v, {anchorCcp=ccp(0.5,0.5), touchNum=4, isShowNum=true})
        end
        if isVip==false or cfg.points>curLv then
            G_addScale9Sp(bkgSp_right, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(bkgSp_right), G_getH(bkgSp_right)), {anchorCcp=ccp(0, 0), childNum = 8})
        elseif drawState2==2 then
            G_addSp(bkgSp_right, ccp(G_getW(bkgSp_right)-5,5), "techPlane_gou.png", {anchorCcp=ccp(1, 0)})
        elseif drawState2==1 then
            G_addSp(bkgSp_right, ccp(0,0), "techPlane_cellBkg11.png", {anchorCcp=ccp(0,0), childNum=6, layerNum=self.layerNum, touchNum=5, callFun=drawRewardFun2, tag=curIdx, opacity=0})
            G_addOneEff(bkgSp_right, ccp(G_getW(bkgSp_right)*0.5, G_getH(bkgSp_right)*0.5+2), 10, "techPlane_draw_eff", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=5})
        end
        sy = sy - G_getH(bkgSp_right) - 3
    end
end

function acTechPlanDialog:updateUI()
    if self.rewardTv then
        local recordPoint=self.rewardTv:getRecordPoint()
        self.rewardTv:reloadData()
        self.rewardTv:recoverToRecordPoint(recordPoint)
    end
end

function acTechPlanDialog:dispose()
    self.bgLayer = nil
    self.layerNum = nil
    G_rp("public/techPlan")
    G_rp("public/acDljj/acDljj")
end