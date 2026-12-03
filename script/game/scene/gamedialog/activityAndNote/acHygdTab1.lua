acHygdTab1=commonDialog:new()

function acHygdTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acHygdTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acHygdTab1:initTableView()
    local vo=acHygdVoApi:getAcVo()
    local cfg = acHygdVoApi:getCfg()

    G_addSp_noPlist(self.bgLayer, "public/acHygd/ac_hygd_newBkg.jpg", ccp(G_SW/2,0), {anchorCcp=ccp(0.5,0)})
    G_addSp_noPlist(self.bgLayer, "public/acHygd/ac_hygd_banner1.jpg", ccp(G_SW/2,G_SH-150), {anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 15, G_SH-170), 4, "ac_hygd_info1_",{anchorCcp=ccp(1,0.5), touchNum=7, scale=1,paramTb={}, childNum=99999})

    local buffNamePosTb = {ccp(250,G_SH-240),ccp(220,G_SH-310),ccp(190,G_SH-380),ccp(160,G_SH-450)}
    for k, v in pairs(cfg.buffList) do
        local buffNameBg = G_addSp(self.bgLayer, buffNamePosTb[v.index], "ac_hygd_textBg.png", {anchorCcp=ccp(0.5,0.5)})
        G_addWrapLb(buffNameBg, ccp(30,G_getH(buffNameBg)/2), getlocal("buff_name_"..k,{v.value*100}), G_getLS(20,14), 150, {anchorCcp=ccp(0,0.5)})
        local buffPicBg = G_addSp(buffNameBg, ccp(0,0), "ac_hygd_buff.png", {anchorCcp=ccp(0.5,0)})
        local buffPic = G_addSp(buffPicBg, ccp(G_getH(buffPicBg)/2,G_getH(buffPicBg)/2), "ac_hygd_buff_"..k..".png", {anchorCcp=ccp(0.5,0.5),scale=0.6})
    end
    local boxBg = G_addSp(self.bgLayer, ccp(G_SW,G_SH-G_is5x(450, 400)), "ac_hygd_boxBg.png", {anchorCcp=ccp(1,0.5)})
    local function boxFun()
        local function update()
            self:updateUI()
        end
        local acTitle=""
        local openDialog=acHygdBoxDialog:new(update)
        local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, self.layerNum+2);
        sceneGame:addChild(vd,self.layerNum + 3)
    end
    local boxPic = G_addSp(boxBg, ccp(0,G_getH(boxBg)/2), "ac_hygd_box.png", {anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=9,callFun=boxFun,scale=0.7})
    G_addLb(boxBg, ccp(0,-25), getlocal("ac_hygd_lb1"), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5)})


    local function rArrow()
        if self.showIdx < 7 then
            self.showIdx = self.showIdx + 1
            self.scrollLayer:runAction(CCMoveTo:create(self.moveTime, ccp(G_SW/2-self.posXTb[self.showIdx], G_is5x(130, 90))))
            self.selBg[self.showIdx-1]:runAction(CCScaleTo:create(self.moveTime, 0.85))
            self.sel[self.showIdx-1]:setVisible(false)
            self.selBg[self.showIdx]:runAction(CCScaleTo:create(self.moveTime, 1))
            self.sel[self.showIdx]:setVisible(true)
            if vo.loginReward[self.showIdx] == nil or (vo.loginReward[self.showIdx] ~= nil and vo.loginReward[self.showIdx] == 1) or (self.showIdx > acHygdVoApi:getCurDay()) then
                if self.btn then
                    self.btn:setEnabled(false)
                end
                if self.btnLb and vo.loginReward[self.showIdx] == 1 then
                    self.btnLb:setString(getlocal("activity_hadReward"))
                elseif self.btnLb then
                    self.btnLb:setString(getlocal("daily_scene_get"))
                end
            else
                if self.btn and self.btnLb then
                    self.btn:setEnabled(true)
                    self.btnLb:setString(getlocal("daily_scene_get"))
                end
            end
        end
    end
    G_addBtn(self.bgLayer, self.layerNum+1, ccp(G_SW-10,330), nil, "ac_hygd_rArrow.png", "ac_hygd_rArrow.png", rArrow,{anchorCcp=ccp(1,0.5),touchNum=7,childNum=9})
    local function lArrow()
        if self.showIdx > 1 then
            self.showIdx = self.showIdx - 1
            self.scrollLayer:runAction(CCMoveTo:create(self.moveTime, ccp(G_SW/2-self.posXTb[self.showIdx], G_is5x(130, 90))))
            self.selBg[self.showIdx+1]:runAction(CCScaleTo:create(self.moveTime, 0.85))
            self.sel[self.showIdx+1]:setVisible(false)
            self.selBg[self.showIdx]:runAction(CCScaleTo:create(self.moveTime, 1))
            self.sel[self.showIdx]:setVisible(true)
            if vo.loginReward[self.showIdx] == nil or (vo.loginReward[self.showIdx] ~= nil and vo.loginReward[self.showIdx] == 1) or (self.showIdx > acHygdVoApi:getCurDay()) then
                if self.btn then
                    self.btn:setEnabled(false)
                end
                if self.btnLb and vo.loginReward[self.showIdx] == 1 then
                    self.btnLb:setString(getlocal("activity_hadReward"))
                elseif self.btnLb then
                    self.btnLb:setString(getlocal("daily_scene_get"))
                end
            else
                if self.btn and self.btnLb then
                    self.btn:setEnabled(true)
                    self.btnLb:setString(getlocal("daily_scene_get"))
                end
            end
        end
    end
    G_addBtn(self.bgLayer, self.layerNum+1, ccp(10,330), nil, "ac_hygd_lArrow.png", "ac_hygd_lArrow.png", lArrow,{anchorCcp=ccp(0,0.5),touchNum=7,childNum=9})

    self.showIdx = 7
    for k, v in pairs(cfg.loginReward) do
        if vo.loginReward[k] == 0 then
            self.showIdx = k
            break
        end
    end
    self.moveTime = 0.15
    self:refreshUIBkg()
end

function acHygdTab1:refreshUIBkg()
    local vo=acHygdVoApi:getAcVo()
    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
        self.UIBkg = nil
    end
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg,2)

    for i = 1, 3, 1 do
		if vo.giftBuy and vo.giftBuy[i] and vo.giftBuy[i][1] > vo.giftBuy[i][2] then
            self.numbg = G_addSp(self.UIBkg, ccp(G_SW-60,G_SH-410), "newNumBg.png", {anchorCcp=ccp(0.5,0.5)})
			break
		end
	end

    -- self.showIdx = 1
    self:showReward()
    local function getReward()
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
                self.parent:update()
                self:updateUI()
            end
        end
        socketHelper:hygd_getLoginReward(self.showIdx,realSwitchSubTab)
    end
    local enabled = true
    if vo.loginReward[self.showIdx] == nil or (vo.loginReward[self.showIdx] ~= nil and vo.loginReward[self.showIdx] == 1) or (self.showIdx > acHygdVoApi:getCurDay()) then
        enabled = false
    end
    self.btn,self.tempmenu,self.btnLb = G_addBtn(self.UIBkg, self.layerNum+1, ccp(G_SW/2,20), getlocal("ac_anniversary2_btn_get"), "newUI_btn2.png", "newUI_btn2.png", getReward,{anchorCcp=ccp(0.5,0),touchNum=15,childNum=9,enabled=enabled})

end

function acHygdTab1:showReward()
    local vo=acHygdVoApi:getAcVo()
    local cfg = acHygdVoApi:getCfg()
    self.selBg = {}
    self.sel = {}
    local bgW = 180
    local bgH = 401
    self.bgW = bgW
    self.bgH = bgH
    self.posXTb={180,180*2,180*3,180*4,180*5,180*6,180*7} --背景板的x坐标
    self.scrollLayer = CCLayer:create()
    self.scrollLayer:setVisible(true)
    self.scrollLayer:setContentSize(CCSizeMake(bgW*9, bgH))
    self.scrollLayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.scrollLayer:registerScriptTouchHandler(tmpHandler, false, (-(self.layerNum-1)*20-9), false)
    self.scrollLayer:setTouchPriority(-(self.layerNum-1)*20-9)
    self.scrollLayer:setAnchorPoint(ccp(0,0))
    self.scrollLayer:setPosition(ccp(G_SW/2-self.posXTb[self.showIdx],G_is5x(130, 90)))
    self.UIBkg:addChild(self.scrollLayer)

    for k, v in pairs(self.posXTb) do
        self.selBg[k] = G_addSp(self.scrollLayer, ccp(self.posXTb[k],G_getH(self.scrollLayer)/2), "ac_hygd_sel.png", {anchorCcp=ccp(0.5,0.5)})
        self.sel[k] = G_addSp(self.selBg[k], getCenterPoint(self.selBg[k]), "ac_hygd_selBg.png", {anchorCcp=ccp(0.5,0.5)})
        G_addLb(self.selBg[k], ccp(G_getW(self.selBg[k])/2,G_getH(self.selBg[k])-5), "DAY"..k, 20, {anchorCcp=ccp(0.5,1)})
        local rewardTb = FormatItem(cfg.loginReward[k].r,nil,true)
        local rewardPosTb = {ccp(50,G_getH(self.selBg[k])-95*1),ccp(G_getW(self.selBg[k])-50,G_getH(self.selBg[k])-95*1),ccp(50,G_getH(self.selBg[k])-95*2),ccp(G_getW(self.selBg[k])-50,G_getH(self.selBg[k])-95*2),ccp(50,G_getH(self.selBg[k])-95*3),ccp(G_getW(self.selBg[k])-50,G_getH(self.selBg[k])-95*3),}
        for m, n in pairs(rewardTb) do
            G_addItem(self.selBg[k], self.layerNum+1, rewardPosTb[m], 80, n, {anchorCcp=ccp(0.5,0.5),touchNum=10,isShowNum=true})
        end
    end
    self:updateRewardBg()
end

function acHygdTab1:touchEvent(fn, x, y, touch)
    local vo=acHygdVoApi:getAcVo()
    if fn == "began" then
        self.touchX = x
        self.bgX = self.scrollLayer:getPositionX()
        if y>G_is5x(130, 90) and y < G_is5x(130, 90) + 401 then
            return true
        end
    elseif fn == "moved" then
        local moveToX = x - self.touchX + self.bgX
        if moveToX <= G_SW/2-self.posXTb[1] + self.bgW/2 and moveToX >= G_SW/2-self.posXTb[7] - self.bgW/2 then
            self.scrollLayer:setPositionX(moveToX)
            local tempA,distance
            for k, v in pairs(self.posXTb) do
                if self.scrollLayer:getPositionX() >= G_SW/2 - v - self.bgW/2 and self.scrollLayer:getPositionX() <= G_SW/2 - v + self.bgW/2 then
                    self.showIdx = k
                elseif self.scrollLayer:getPositionX() < G_SW/2 - self.posXTb[7] - self.bgW/2 then
                    self.showIdx = 7
                elseif self.scrollLayer:getPositionX() > G_SW/2 - self.posXTb[1] + self.bgW/2 then
                    self.showIdx = 1
                end

                if k ~= #self.posXTb and self.scrollLayer:getPositionX() <= G_SW/2 - self.posXTb[k] and self.scrollLayer:getPositionX() >= G_SW/2 - self.posXTb[k+1] then
                    tempA = k
                    distance = (G_SW/2 - self.posXTb[k] - self.scrollLayer:getPositionX())/self.bgW
                end
            end
            self:updateRewardBg(tempA,distance)
        end

    elseif fn == "ended" then --触摸结束，背景框回中，中间背景框正常大小，其他0.85，显示选中框
        if vo.loginReward[self.showIdx] == nil or (vo.loginReward[self.showIdx] ~= nil and vo.loginReward[self.showIdx] == 1) or (self.showIdx > acHygdVoApi:getCurDay()) then
            if self.btn then
                self.btn:setEnabled(false)
            end
            if self.btnLb and vo.loginReward[self.showIdx] == 1 then
                self.btnLb:setString(getlocal("activity_hadReward"))
            elseif self.btnLb then
                self.btnLb:setString(getlocal("daily_scene_get"))
            end
        else
            if self.btn and self.btnLb then
                self.btn:setEnabled(true)
                self.btnLb:setString(getlocal("daily_scene_get"))
            end
        end
        for k, v in pairs(self.posXTb) do
            if self.scrollLayer:getPositionX() >= G_SW/2 - v - self.bgW/2 and self.scrollLayer:getPositionX() <= G_SW/2 - v + self.bgW/2 then
                self.scrollLayer:runAction(CCMoveTo:create(self.moveTime, ccp(G_SW/2-v, G_is5x(130, 90))))
                self.showIdx = k
            elseif self.scrollLayer:getPositionX() < G_SW/2 - self.posXTb[7] - self.bgW/2 then
                self.scrollLayer:runAction(CCMoveTo:create(self.moveTime, ccp(G_SW/2-self.posXTb[7], G_is5x(130, 90))))
                self.showIdx = 7
            elseif self.scrollLayer:getPositionX() > G_SW/2 - self.posXTb[1] + self.bgW/2 then
                self.scrollLayer:runAction(CCMoveTo:create(self.moveTime, ccp(G_SW/2-self.posXTb[1], G_is5x(130, 90))))
                self.showIdx = 1
            end
        end
        self:updateRewardBg()
    end
end

function acHygdTab1:updateRewardBg(idx,distance)
    for k, v in pairs(self.posXTb) do
        if idx then
            if idx and k == idx+1 then
                self.selBg[k]:setScale(0.85+0.15*distance)
            elseif idx and k == idx then
                self.selBg[k]:setScale(1-0.15*distance)
            end
            if distance > 0.5 then
                self.sel[idx+1]:setVisible(true)
                self.sel[idx]:setVisible(false)
            else
                self.sel[idx+1]:setVisible(false)
                self.sel[idx]:setVisible(true)
            end
        else
            if k~=self.showIdx then
                self.selBg[k]:setScale(0.85)
                self.sel[k]:setVisible(false)
            else
                self.selBg[k]:setScale(1)
                self.sel[k]:setVisible(true)
            end
        end
    end
end

function acHygdTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    local vo = acHygdVoApi:getAcVo()
    if vo ~= nil then
        if vo.loginReward[self.showIdx] == nil or (vo.loginReward[self.showIdx] ~= nil and vo.loginReward[self.showIdx] == 1) or (self.showIdx > acHygdVoApi:getCurDay()) then
            if self.btn then
                self.btn:setEnabled(false)
            end
            if self.btnLb and vo.loginReward[self.showIdx] == 1 then
                self.btnLb:setString(getlocal("activity_hadReward"))
            elseif self.btnLb then
                self.btnLb:setString(getlocal("daily_scene_get"))
            end
        else
            if self.btn and self.btnLb then
                self.btn:setEnabled(true)
                self.btnLb:setString(getlocal("daily_scene_get"))
            end
        end
    end
    local isShow = false
    for i = 1, 3, 1 do
		if vo.giftBuy and vo.giftBuy[i] and vo.giftBuy[i][1] > vo.giftBuy[i][2] then
            isShow = true
            if self.numbg == nil then
                self.numbg = G_addSp(self.UIBkg, ccp(G_SW-60,G_SH-410), "newNumBg.png", {anchorCcp=ccp(0.5,0.5)})
            end
			break
		end
	end
    if isShow == false and self.numbg and tolua.cast(self.numbg, "CCSprite") then
        self.numbg:removeFromParentAndCleanup(true)
        self.numbg = nil
    end
end

function acHygdTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acHygdTab1:setLayerEnable(state)
    if self.scrollLayer then
        self.scrollLayer:setTouchEnabled(state)
    end
end