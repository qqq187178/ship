acHygdTab3=commonDialog:new()

function acHygdTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acHygdTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acHygdTab3:initTableView()
    local cfg = acHygdVoApi:getCfg()
    self.coinPic = {}
    G_addSp_noPlist(self.bgLayer, "public/acHygd/ac_hygd_banner3.jpg", ccp(G_SW/2,G_SH-150), {anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-170), 3, "ac_hygd_info3_",{anchorCcp=ccp(1,0.5), touchNum=7, scale=1,paramTb={{},{cfg.useLimit},{}}, childNum=99999})

    self.taskProgress = 0
    self.curIdx = 1
    self:refreshUIBkg()

    -- 任务数据
    self.tabBtn = {}
    self.tabBtnLb = {}
    local btnPos={ccp(G_SW/2-150,G_SH-530),ccp(G_SW/2+150,G_SH-530)}

    local function setLbColor()
        for k, v in pairs(self.tabBtnLb) do
            if k == self.curIdx then
                v:setColor(ccc3(253,239,190))
            else
                v:setColor(ccc3(164,164,164))
            end
        end
    end
    for i = 1, 2, 1 do
        local function tabBtnFun()
            self.curIdx = i
            self:updateUI(true)
            setLbColor()
        end
        self.tabBtn[i] = GetButtonItem("ac_hygd_taboff.png","ac_hygd_tabon.png","ac_hygd_tabon.png",tabBtnFun,nil,nil,nil,nil,nil,nil,nil,true)
        local moveMenu=CCMenu:createWithItem(self.tabBtn[i])
        moveMenu:setAnchorPoint(ccp(0,1))
        moveMenu:setPosition(btnPos[i])
        moveMenu:setTouchPriority(-(self.layerNum-1)*20-9)
        self.bgLayer:addChild(moveMenu)
        self.tabBtnLb[i] = G_addLb(self.tabBtn[i],getCenterPoint(self.tabBtn[i]), getlocal("ac_hygd_tab3_tab"..i),G_getLS(20,14), {anchorCcp=ccp(0.5,0.5)})
    end
    setLbColor()
    

    local cellH = 190
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    local function lenFun()
        if self.curIdx == 1 then
            return math.ceil(#cfg.shopList1/4)
        else
            return math.ceil(#cfg.shopList2/4)
        end
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(G_SW, G_SH-600), callFun, callFun2, cellH, len, {getLenFun=lenFun})

end

function acHygdTab3:tvHandler(cell,idx,cellH)
    local vo=acHygdVoApi:getAcVo()
    for k, v in pairs(self.tabBtn) do
        if k == self.curIdx then
            v:setEnabled(false)
        else
            v:setEnabled(true)
        end
    end
    local cfg = acHygdVoApi:getCfg()

    local posX = {G_SW/2-233,G_SW/2-78,G_SW/2+78,G_SW/2+233}

    for i = 1, 4, 1 do
        local item,itemBg,btnStr,btnEnable
        if cfg["shopList"..self.curIdx][idx*4+i] and cfg["shopList"..self.curIdx][idx*4+i].r then
            itemBg = G_addSp(cell, ccp(posX[i],cellH/2), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5,0.5)})
            local rewardTb = FormatItem(cfg["shopList"..self.curIdx][idx*4+i].r)
            G_addItem(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2+20), 80, rewardTb[1], {anchorCcp=ccp(0.5,0.5),isShowNum=true})
            item = rewardTb[1]
        elseif cfg["shopList"..self.curIdx][idx*4+i] and cfg["shopList"..self.curIdx][idx*4+i].pool then
            itemBg = G_addSp(cell, ccp(posX[i],cellH/2), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5,0.5)})
            local function showPool()
                local titleStr=getlocal("ac_hygd_tab3_pooltitle")
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acChirstmas/acChristmas.plist")
                smallDialog:showTableViewRewardSure("TankInforPanel.png",CCSizeMake(500,600),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),titleStr,FormatItem(cfg[cfg["shopList"..self.curIdx][idx*4+i].pool],nil,true),true,self.layerNum+3)
            end
            G_addSp(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2+20), "iconBg_blue.png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,callFun=showPool,scale=0.8})
            G_addSp(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2+20), "ac_hygd_"..cfg["shopList"..self.curIdx][idx*4+i].pool..".png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,callFun=showPool,scale=0.8})
            item = {pic = "ac_hygd_"..cfg["shopList"..self.curIdx][idx*4+i].pool..".png", pool = cfg["shopList"..self.curIdx][idx*4+i].pool}
        end
        local function buyFunction()
            if self.curIdx == 2 or item.pool ~= nil then
                local function callBack(costNum,discountNum)
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.hygd then
                            acHygdVoApi:updateData(sData.data.hygd) 
                            FormatItem2(sData.data.hygd.reward, true, true)
                            if self.curIdx == 2 then
                                playerVoApi:setGems(playerVoApi:getGems()-costNum)
                            end
                            self:updateUI()
                        end
                    end
                    socketHelper:hygd_shopBuy(self.curIdx,idx*4+i,discountNum,realSwitchSubTab)
                end
                local sliderMax,sliderMin
                local costItem = {num = cfg["shopList"..self.curIdx][idx*4+i].needPropNums,pic = FormatItem(cfg.shopProp)[1].pic}
                local height = 320
                if cfg["shopList"..self.curIdx][idx*4+i].usePropNums then
                    sliderMax = math.min(cfg["shopList"..self.curIdx][idx*4+i].usePropNums,vo.item2,cfg["shopList"..self.curIdx][idx*4+i].usePropNums,cfg["shopList"..self.curIdx][idx*4+i].gems)
                    if cfg["shopList"..self.curIdx][idx*4+i].gems > playerVoApi:getGems() then
                        sliderMin = cfg["shopList"..self.curIdx][idx*4+i].gems - playerVoApi:getGems()
                    else
                        sliderMin = 0
                    end
                    costItem = {num = cfg["shopList"..self.curIdx][idx*4+i].gems,pic = "IconGold.png"}
                    height = 450
                end
                local td = acHygdShopSDialog:new(item,callBack,sliderMax,costItem,sliderMin)
                local params = {layerNum = self.layerNum+1, titleStr = getlocal("ac_hygd_tab3_buytitle"), width = 560, height = height}
                td:init(params)
            else
                local function callBack(num)
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.hygd then
                            acHygdVoApi:updateData(sData.data.hygd) 
                            FormatItem2(sData.data.hygd.reward, true, true)
                            self:updateUI()
                        end
                    end
                    socketHelper:hygd_shopBuy(self.curIdx,idx*4+i,0,realSwitchSubTab,num)
                end
                local price = cfg["shopList"..self.curIdx][idx*4+i].needPropNums
                local costItem = {hygd={{p1=price,index=1}}}
                -- item.num=1
                local maxNum = math.floor(vo.item1/price)
                if cfg["shopList"..self.curIdx][idx*4+i].limit then
                    maxNum = math.min(math.floor(vo.item1/price),cfg["shopList"..self.curIdx][idx*4+i].limit-vo.shopList[self.curIdx][idx*4+i])
                end
                G_showSelectNumNewSDQuick(self.layerNum+1,callBack,item,maxNum,FormatItem(costItem)[1],0.5)
            end
        end

        if self.curIdx == 1 and cfg["shopList"..self.curIdx][idx*4+i] then
            btnStr = cfg["shopList"..self.curIdx][idx*4+i].needPropNums
            local costPic = G_addSp(itemBg, ccp(G_getW(itemBg)/2-string.len(tostring(btnStr))*8,-2), "ac_hygd_item1.png", {anchorCcp=ccp(1,0),childNum=9})
            costPic:setScale(40/G_getW(costPic))
        elseif self.curIdx == 2 and cfg["shopList"..self.curIdx][idx*4+i] then
            btnStr = cfg["shopList"..self.curIdx][idx*4+i].gems
            local discountBg = G_addSp(itemBg, ccp(0,37), "supplyShop_discount_3.png", {anchorCcp=ccp(0,0)})
            G_addLb(discountBg, ccp(5,G_getH(discountBg)/2), getlocal("ac_hygd_tab3_discountLb"), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
            G_addLb(discountBg, ccp(G_getW(discountBg)+5,G_getH(discountBg)/2), math.max(0,cfg["shopList"..self.curIdx][idx*4+i].gems - cfg["shopList"..self.curIdx][idx*4+i].usePropNums), G_getLS(20,16), {anchorCcp=ccp(0,0.5)})
            local costPic = G_addSp(itemBg, ccp(G_getW(itemBg)/2-string.len(tostring(btnStr))*8,4), "IconGold.png", {anchorCcp=ccp(1,0),childNum=9})
            costPic:setScale(30/G_getW(costPic))
        end

        -- if cfg["shopList"..self.curIdx][idx*4+i] and cfg["shopList"..self.curIdx][idx*4+i].limit then
        --     local temp = vo.shopList[self.curIdx][idx*4+i]
            
        --     G_addLb(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)-2), getlocal("ac_allianceshare_lab11",{temp,cfg["shopList"..self.curIdx][idx*4+i].limit}), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})
        -- end

        if cfg["shopList"..self.curIdx][idx*4+i] then
            btnEnable = true
            local temp = vo.shopList[self.curIdx][idx*4+i]
            local price = (self.curIdx == 1) and cfg["shopList"..self.curIdx][idx*4+i].needPropNums or (cfg["shopList"..self.curIdx][idx*4+i].gems - math.min(vo.item2,cfg["shopList"..self.curIdx][idx*4+i].usePropNums))
            local havenum = (self.curIdx == 1) and vo.item1 or playerVoApi:getGems()
            if (price > havenum) then
                btnEnable = false
            end
            if cfg["shopList"..self.curIdx][idx*4+i].limit then
                G_addLb(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)-2), getlocal("ac_allianceshare_lab11",{temp,cfg["shopList"..self.curIdx][idx*4+i].limit}), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})
                if (temp >= cfg["shopList"..self.curIdx][idx*4+i].limit) then
                    btnEnable = false
                end
            end
        end

        if itemBg then
            self.buyBtn,self.temp,self.btnLb = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2,0), btnStr, "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunction, {anchorCcp=ccp(0.5,0),enabled=btnEnable})
        end
        
    end

end

function acHygdTab3:refreshUIBkg()
    local vo=acHygdVoApi:getAcVo()

    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg,2)
    local cfg = acHygdVoApi:getCfg()

    if self.curIdx == 1 then
        self.numlb = G_addLb(self.UIBkg, ccp(G_SW/2,G_SH-580), vo.item1, 20, {anchorCcp=ccp(0.5,0.5)})
    else
        self.numlb = G_addLb(self.UIBkg, ccp(G_SW/2,G_SH-580), vo.item2, 20, {anchorCcp=ccp(0.5,0.5)})
    end
    self.coinPic[1] = G_addItem(self.numlb, self.layerNum+1, ccp(0,G_getH(self.numlb)/2), 35, FormatItem(cfg.shopProp)[1], {anchorCcp=ccp(1,0.5),isNoBg=true})
    self.coinPic[2] = G_addItem(self.numlb, self.layerNum+1, ccp(0,G_getH(self.numlb)/2), 35, FormatItem(cfg.discountProp)[1], {anchorCcp=ccp(1,0.5),isNoBg=true})
    if self.curIdx == 1 then
        self.coinPic[1]:setVisible(true)
        self.coinPic[1]:setPosition(ccp(0,G_getH(self.numlb)/2))
        self.coinPic[2]:setVisible(false)
        self.coinPic[2]:setPosition(ccp(9999,9999))
    else
        self.coinPic[1]:setVisible(false)
        self.coinPic[1]:setPosition(ccp(9999,9999))
        self.coinPic[2]:setVisible(true)
        self.coinPic[2]:setPosition(ccp(0,G_getH(self.numlb)/2))
    end

    local proBar = AddProgramTimer(self.UIBkg,ccp(G_VisibleSizeWidth/2-10  ,G_SH-400),11,12,nil,"ac_hygd_proBg.png", "ac_hygd_pro.png",13,1,1)
    local timerSpriteLv = self.UIBkg:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")

    local taskProgress = vo.chargeGem

    G_addLb(self.UIBkg, ccp(10,G_SH-250), getlocal("ac_aiyf_lb2",{taskProgress}), G_getLS(20,14), {anchorCcp=ccp(0,1)})

    local function gotoCharge()
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    G_addBtn(self.UIBkg, self.layerNum, ccp(G_SW/2,G_SH-465), getlocal("ac_jhxg_tab1_btn2"), "newUI_btn2.png", "newUI_btn2.png", gotoCharge, {anchorCcp=ccp(0.5,0.5),touchNum=7})

    G_addLb(proBar, ccp(0,-5), 0, 20, {anchorCcp=ccp(0.5,1)})


    local per = taskProgress / cfg.chargeReward[1].value1 / #cfg.chargeReward * 100
    for k, v in pairs(cfg.chargeReward) do
        G_addLb(proBar, ccp((k/#cfg.chargeReward)*G_getW(proBar),-5), v.value1, 20, {anchorCcp=ccp(0.5,1)})
        local rewardBg = G_addSp(proBar, ccp((k/#cfg.chargeReward)*G_getW(proBar),10), "ac_hygd_iconBg.png", {anchorCcp=ccp(0.5,0)})
        local function getReward(object,name,tag)
            if v.value1 > taskProgress then
                do return end
            end
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.hygd then
                    acHygdVoApi:updateData(sData.data.hygd) 
                    FormatItem2(sData.data.hygd.rewards, true, true)
                    self:updateUI()
                end
            end
            socketHelper:hygd_getChargeReward(tag-20000,realSwitchSubTab)
        end
        local isGray
        if vo.chargeReward[k] == 1 then
            isGray = true
        end
        local diaPic = G_addSp(rewardBg, ccp(G_getW(rewardBg)/2,G_getH(rewardBg)/2+6), "ac_hygd_proReward"..k..".png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=11,tag=20000+k,callFun=getReward,scale=0.5,isGray=isGray})
        if vo.chargeReward[k] == 1 then
            G_addSp(rewardBg, ccp(G_getW(rewardBg)/2,G_getH(rewardBg)/2+6), "ac_hygd_gou.png", {anchorCcp=ccp(0.5,0.5),scale=1.8})
        end
        G_addLb(diaPic, ccp(G_getW(diaPic)/2,-5), v.r.hygd[1].p2, 18*2, {anchorCcp=ccp(0.5,0)})
        if k ~= #cfg.chargeReward then
            if taskProgress >= v.value1 and taskProgress < cfg.chargeReward[k+1].value1 then
                per = 100*(k/#cfg.chargeReward)+100*((taskProgress-v.value1)/(cfg.chargeReward[k+1].value1-v.value1))/#cfg.chargeReward
            end
        elseif k == #cfg.chargeReward then
            if taskProgress >= v.value1 then
                per = 100
            end
        end
        if v.value1 <= taskProgress and isGray ~= true then
            local sp = G_addSp(rewardBg, ccp(G_getW(rewardBg)/2,G_getH(rewardBg)/2+6), "ac_hygd_canReward.png", {anchorCcp=ccp(0.5,0.5),scale=0.3,childNum=-1})
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            sp:setBlendFunc(blendFunc)
            local acRotate = CCRotateBy:create(1,90)
            local acForever = CCRepeatForever:create(acRotate)
            sp:runAction(acForever)
        end
    end

    timerSpriteLv:setPercentage(per)

end

function acHygdTab3:updateUI(clickTab)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    local vo=acHygdVoApi:getAcVo()

    self.numlb:setString((self.curIdx==1) and vo.item1 or vo.item2)
    if self.curIdx == 1 then
        self.coinPic[1]:setVisible(true)
        self.coinPic[1]:setPosition(ccp(0,G_getH(self.numlb)/2))
        self.coinPic[2]:setVisible(false)
        self.coinPic[2]:setPosition(ccp(9999,9999))
    else
        self.coinPic[1]:setVisible(false)
        self.coinPic[1]:setPosition(ccp(9999,9999))
        self.coinPic[2]:setVisible(true)
        self.coinPic[2]:setPosition(ccp(0,G_getH(self.numlb)/2))
    end

    if clickTab == true then
        self.tv:reloadData()
    else
        self:refreshUIBkg()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acHygdTab3:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
