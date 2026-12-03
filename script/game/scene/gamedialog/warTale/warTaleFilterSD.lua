-- 战争传记 筛选弹板
warTaleFilterSD=newSmallDialog:new()

function warTaleFilterSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function warTaleFilterSD:disposeOther() 
    G_rj("public/warTale/warTale_sdBg_M.png")
end

function warTaleFilterSD:initContent()
    local cfg = warTaleVoApi:getCfg()

    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setPosition(9999,9999)

    -- 背景图
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/warTale/warTale_sdBg_M.png", ccp(self.dialogWidth/2,self.dialogHeight/2), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local bgH = G_getH(bgSp)
    self.bgSprite = bgSp
    self.bgH = bgH
    self.bgW = G_getW(bgSp)
    -- 关闭按钮
    local function closeFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    G_addBtn(bgSp, self.layerNum, ccp(516, bgH), "", "warTale_btnClose.png", "warTale_btnClose.png", closeFunc, {anchorCcp=ccp(0.5,0),childNum=1,touchNum=8})
    -- 标题
    self.titleLb:setVisible(false)
    local titleBg = G_addSp(bgSp, ccp(self.bgW/2, bgH-40), "warTale_sdTitleBg.png", {childNum=4,anchorCcp=ccp(0.5, 1)})
    G_addLb(titleBg, getCenterPoint(titleBg), getlocal("warTale_lb11"), G_getLS(20,18), {anchorCcp = ccp(0.5, 0.5)})
    G_addSp(bgSp, ccp(self.bgW/2, titleBg:getPositionY()-G_getH(titleBg)-5), "warTale_sdTitleLine.png", {childNum=4,anchorCcp=ccp(0.5, 1)})

    local statTextTb = {life=getlocal("tankBlood"),decritical=getlocal("help5_t2_t15"),avoid=getlocal("help5_t2_t13"),armor=getlocal("superEquip_attUp_armor"),arp=getlocal("superEquip_attUp_arp"),accurate=getlocal("help5_t2_t12"),critical=getlocal("help5_t2_t14"),first=getlocal("acTechUp_skillName_2_1")}
    local attTb = {}
    local attTbTemp = {}
    local index = 1
    for k, v in pairs(cfg.car[self.dataTb.taleType]) do
        for kk, vv in pairs(v.att) do
            if attTbTemp[kk] == nil then
                attTbTemp[kk] = 1
                attTb[index] = kk
                index = index + 1
            end
        end
    end
    local startPosX = 125
    local startPosY = 455
    local checkBoxX = startPosX
    local resultTb = {}
    self.resultTb = resultTb
    self.attTb = attTb

    local cellH = 60
    local tvY = 100
	local isMoved
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(self.bgSprite, ccp(0, tvY), self.layerNum, CCSizeMake(self.bgW, G_getH(self.bgSprite)-tvY-90), callFun, callFun2, cellH, #attTb, {childNum=3,touchNum=7})

    -- local function onClickCheckBox(tag, obj)
    --     if obj and tolua.cast(obj, "CCMenuItemToggle") then
    --         resultTb["showUnlocked"] = obj:getSelectedIndex()
    --     end
    -- end
    -- checkBox, checkBoxItem = G_createCheckBox("LegionCheckBtnUn.png", "LegionCheckBtn.png", onClickCheckBox)
    -- checkBox:setPosition(ccp(G_getW(self.bgSprite)/2-10,G_getH(self.bgSprite)-485))
    -- checkBox:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    -- checkBoxItem:setScale(0.7)
    -- self.bgLayer:addChild(checkBox)
    -- local tempLb = G_addLb(self.bgLayer, ccp(G_getW(self.bgSprite)/2+20,G_getH(self.bgSprite)-485), getlocal("warTale_lb28"), G_getLS(20, 18), {childNum=3,anchorCcp = ccp(0, 0.5)})
    -- checkBox:setPosition(ccp(G_getW(self.bgSprite)/2+30-G_getW(tempLb)/2,G_getH(self.bgSprite)-485))
    -- tempLb:setPosition(ccp(G_getW(self.bgSprite)/2+60-G_getW(tempLb)/2,G_getH(self.bgSprite)-485))

    local function sureFunc()
        self.dataTb.sureCallFun(resultTb)
        self:closeNew()
    end
    G_addBtn(self.bgSprite, self.layerNum, ccp(G_getW(self.bgSprite)/2, 70), getlocal("confirm"), "warTale_btn_lottery.png", "warTale_btn_lottery.png", sureFunc, {anchorCcp=ccp(0.5, 0.5),childNum=1,touchNum=9})

end

function warTaleFilterSD:tvHandler(cell,idx,cellH)
    local checkBoxX = 120
    local startPosY = cellH/2
    local statTextTb = {life=getlocal("tankBlood"),decritical=getlocal("help5_t2_t15"),avoid=getlocal("help5_t2_t13"),armor=getlocal("superEquip_attUp_armor"),arp=getlocal("superEquip_attUp_arp"),accurate=getlocal("help5_t2_t12"),critical=getlocal("help5_t2_t14"),first=getlocal("acTechUp_skillName_2_1")}
    local cellAtt = self.attTb[idx+1]
    local function onClickCheckBox(tag, obj)
        if obj and tolua.cast(obj, "CCMenuItemToggle") then
            self.resultTb[cellAtt] = obj:getSelectedIndex()
        end
    end
    checkBox, checkBoxItem = G_createCheckBox("warTale_check0.png", "warTale_check1.png", onClickCheckBox)
    checkBox:setPosition(ccp(checkBoxX, startPosY))
    checkBox:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    cell:addChild(checkBox)
    local statStr = statTextTb[cellAtt] or getlocal("statName_"..cellAtt)
    local tempLb = G_addWrapLb(cell, ccp(checkBoxX+25, startPosY+0), statStr, G_getLS(20, 18), 300,{childNum=3,anchorCcp = ccp(0, 0.5), fColor = ccc3(45,39,31)})
end