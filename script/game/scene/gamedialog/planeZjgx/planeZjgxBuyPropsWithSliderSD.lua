-- 新的批量购买道具的弹板（2021）
planeZjgxBuyPropsWithSliderSD=newSmallDialog:new()

function planeZjgxBuyPropsWithSliderSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("boatImage/newUI2/newUI_tankFactory")

	return nc
end

function planeZjgxBuyPropsWithSliderSD:dispose()
    G_rp("boatImage/newUI2/newUI_tankFactory")
    G_rj("public/plane/planeZjgx/planeZjgxItemBuyTopBG.png")
    self.itemCost = nil
    self.itemCostLb = {}
    self.slider = nil
    self.maxNum = nil
    self.numLb = nil
    self.useNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "CCSprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

end

function planeZjgxBuyPropsWithSliderSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    
    self:initMainContent(self.dataTb)
end

function planeZjgxBuyPropsWithSliderSD:initMainContent(dataTb)
    -- 顶部的背景图
    local topItemBg = G_addSp_noPlist(self.bgLayer, "public/plane/planeZjgx/planeZjgxItemBuyTopBG.png", ccp(self.bgSize.width/2, self.bgSize.height - 50), {anchorCcp=ccp(0.5, 1), childNum=1})
    -- 道具图标、名字、描述
    local buyItem = dataTb.buyItem
    self.maxNum = dataTb.maxNum
    self.itemCost = dataTb.costTb
    self.itemCostLb = {}
    if dataTb.useNum and dataTb.useNum > 0 then
        self.useNum=dataTb.useNum
    else
        self.useNum=1
    end

    if buyItem then

        -- 图标
        local itemIcon, iconScale = G_getItemIcon(buyItem, 100)
        itemIcon:setAnchorPoint(ccp(0.5,0.5))
        itemIcon:setPosition(G_getW(topItemBg)/2, 144)
        topItemBg:addChild(itemIcon, 1)

        -- 名字
        local nameLb = G_addLb(topItemBg, ccp(G_getW(topItemBg)/2, itemIcon:getPositionY() - G_getH(itemIcon)*0.5*iconScale - 15), buyItem.name, G_getLS(20, 18), {anchorCcp=ccp(0.5, 1), childNum=2, fColor=G_subTitleColor})

        -- 描述
        local descLb = G_addWrapLb(topItemBg, ccp(nameLb:getPositionX(), nameLb:getPositionY() - G_getH(nameLb) - 35), getlocal(buyItem.desc), G_getLS(20,18), self.bgSize.width-20, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="center"})
    end


    -- 滑动条背景
    local sliderBgSp=G_addScale9Sp(self.bgLayer, ccp(G_getW(topItemBg)/2, 120), "grayAlphaCommonBG.png", CCRect(10,10,1,1), CCSizeMake(self.bgSize.width - 15, 130), {anchorCcp=ccp(0.5, 0), chilNum=2} )

    -- 滑动条以及数量展示
    self:addSlider(sliderBgSp)

    -- 花费资源
    self:initCostTb()
    
    -- 购买按钮
    local function buyHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if dataTb.callback then
            dataTb.callback(self.useNum)
        end
        self:close()
    end
    local buyBtnSize=25
    if G_getCurChoseLanguage()=="ru" then
        buyBtnSize=22
    end
    local btnString=dataTb.btnStr or getlocal("buy")
    local buyItem = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2, 20), btnString, "newUI_btn1.png", "newUI_btn1.png", buyHandler, {anchorCcp=ccp(0.5,0), touchNum=5, childNum=1})
end

function planeZjgxBuyPropsWithSliderSD:addSlider(parent)
    local function sliderTouch(handler,object)
        if self.slider then
            self:refreshBuyNum()
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-3);
    slider:setIsSallow(true);
    slider:setMinimumValue(1)
    slider:setMaximumValue(self.maxNum)
    slider:setPosition(ccp(G_getW(parent)/2, G_getH(parent)-40))
    slider:setTag(99)
    parent:addChild(slider,2)
    self.slider=slider

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= 0 then
            slider:setValue(valueNum)
        end
    end
    local function touchNumBg(object,name,tag)
        if self.maxNum then
          local numLen = string.len(self.maxNum)
          smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("youhua_buyNum"),getlocal("youhua_setPropNum"))
        end
    end

    local numBg = G_addSp(parent, ccp(G_getW(parent)/2, 20), "newUI_lbBkg.png", {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=4, layerNum=self.layerNum, callFun=touchNumBg})
    self.numLb = G_addLb(numBg, G_getC(numBg), math.floor(slider:getValue()).."/"..self.maxNum, 22, {anchorCcp=ccp(0.5,0.5)})

    local function touchAdd()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        slider:setValue(slider:getValue()+1);
    end
    
    local function touchMinus()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end

    local addSp = G_addSp(parent, ccp(G_getW(parent) - 70, G_getH(parent)-40), "newUI_plusBtn.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3, layerNum=self.layerNum, callFun=touchAdd})
    local minusSp = G_addSp(parent, ccp(70, G_getH(parent)-40), "newUI_minBtn.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3, layerNum=self.layerNum, callFun=touchMinus})

end

function planeZjgxBuyPropsWithSliderSD:initCostTb()
    local costY = 90
    for k,v in pairs(self.itemCost) do
        local cost = 9999999
        cost = self.useNum * v

        local costLb=G_addLb(self.bgLayer, ccp(self.bgSize.width/2, costY), FormatNumber(cost), 25, {anchorCcp=ccp(0.5,0.5)})
        self.itemCostLb[k] = costLb

        local picStr
        local iconSize = 33
        local isEnought = false
        if k == "gem" then
            if (playerVoApi:getGems() >= cost)then
                isEnought = true
            end
            picStr = "IconGold.png"
        end
        if isEnought == false then
            costLb:setColor(G_ColorRed)
        else
            costLb:setColor(G_ColorWhite)
        end
        
        if picStr then -- 资源图标
            local costIcon = G_addSp(costLb, ccp(-2,G_getH(costLb)/2), picStr, {anchorCcp=ccp(1, 0.5)})
            costIcon:setScale(iconSize/G_getW(costIcon))
        end
    end
end

-- 刷新滑动条控制的购买道具的数量
function planeZjgxBuyPropsWithSliderSD:refreshBuyNum()
    local count = math.floor(self.slider:getValue())
    -- 购买数量
    self.useNum=count                
    if self.numLb then
        self.numLb:setString(self.useNum.."/"..self.maxNum)
    end

    -- 花费
    for k,v in pairs(self.itemCost) do
        local costLb = self.itemCostLb[k]
        if costLb then
            local cost = 9999999
            cost = self.useNum * v
            costLb:setString(FormatNumber(cost))

            local isEnought = false
            if k == "gem" then
                if (playerVoApi:getGems() >= cost)then
                    isEnought = true
                end
            end
            if isEnought == false then
                costLb:setColor(G_ColorRed)
            else
                costLb:setColor(G_ColorWhite)
            end
        end
    end
end