-- 军阵 旗帜拆卸材料展示弹板
armyFormationFlagUnloadSD=newSmallDialog:new()

function armyFormationFlagUnloadSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function armyFormationFlagUnloadSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    
    self:initItemContent(self.dataTb)
end

function armyFormationFlagUnloadSD:initItemContent(dataTb)
    local itemData = dataTb.itemData
    local descStr = dataTb.descStr
    local callFun = dataTb.callFun
    local isBatch = dataTb.isBatch

    -- 描述
    local descLb = G_addWrapLb(self.bgLayer, ccp(20, self.bgSize.height - 60), descStr, G_getLS(20,18), self.bgSize.width - 40, {anchorCcp=ccp(0, 1), childNum=2, lbType="left", fColor=G_subTitleColor})

    -- 道具
    local bgH = descLb:getPositionY() - G_getH(descLb) - 10 - 95
    local itemBg = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, 95), "newUI_bkg3.png", CCRect(14, 14, 1, 1), CCSizeMake(self.bgSize.width - 10, bgH), {anchorCcp=ccp(0.5, 0), childNum=1})
    local itemIcon, iconScale = G_getItemIcon(itemData, 100, true, self.layerNum)
    itemIcon:setAnchorPoint(ccp(0.5,0.5))
    itemIcon:setPosition(getCenterPoint(itemBg))
    itemBg:addChild(itemIcon, 1)

    local numLabel = GetTTFLabel("x"..FormatNumber(itemData.num), 18/iconScale)
    numLabel:setAnchorPoint(ccp(1,0))
    numLabel:setPosition(G_getW(itemIcon)-5, 5)
    itemIcon:addChild(numLabel,1)

    -- 按钮 115
    local btnY = 50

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
    local cancelBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2-115, btnY), getlocal("cancel"), "newUI_btn1.png", "newUI_btn1.png", closeFunc, {anchorCcp=ccp(0.5, 0.5)})

    local function confirmFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if callFun then
            callFun()
        end
        self:close()
    end
    local confirmBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2+115, btnY), getlocal("armyFormation_lb_btnReset"), "newUI_btn2.png", "newUI_btn2.png", confirmFunc, {anchorCcp=ccp(0.5, 0.5)})

end