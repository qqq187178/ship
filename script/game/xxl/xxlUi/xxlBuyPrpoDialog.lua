xxlBuyPrpoDialog=smallDialog:new()

function xxlBuyPrpoDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function xxlBuyPrpoDialog:init(layerNum, dialogSize)
    local strHeight2 = G_getLS(40,25)
    self.layerNum=layerNum

    self.isTouch=true
    self.isUseAmi=true

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134, 100, 2, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=dialogSize
    self.bgLayer:setContentSize(self.bgSize)
    
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

    local function nilFunc()
        self:close()
    end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)

    self.tvW=self.bgSize.width
    self.tvH=self.bgSize.height
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = XXL_getTv(self.bgLayer, ccp(0,6), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, 1)
    
    self:show()

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))

    return self.bgLayer
end

function xxlBuyPrpoDialog:tvHandler(cell,idx,cellH)
    XXL_getLb(cell, ccp(self.tvW*0.5, self.tvH-25), getlocal("xxl_fight_lb31"), G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})

    local posX={self.tvW*0.2, self.tvW*0.5, self.tvW*0.8}
    local posY=self.tvH-120
    local itemTb=xxlMag:ins():getItemTb()
    for i=1,3 do
        local bkg=XXL_getSp(cell, ccp(posX[i], posY), "xxl_p_useItemBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
        if itemTb[i]>0 then
            XXL_getSp(bkg, XXL_getCenterP(bkg), "xxl_p_useItem"..i..".png", {anchorCcp=ccp(0.5,0.5), childNum=3})
            XXL_getLb(bkg, ccp(XXL_getW(bkg), 0), "x"..itemTb[i], 22, {anchorCcp=ccp(0.5,0.5)})
        else
            XXL_getSp(bkg, XXL_getCenterP(bkg), "xxl_p_useItemPlus.png", {anchorCcp=ccp(0.5,0.5)})
        end
    end

    for j=1,3 do
        local cfg=sxrpgCfg.toolList[j]
        local bkg=XXL_getScale9Sp(cell, ccp(self.tvW*0.5, 3*135-(j-1)*135), "xxl_p_useItemBkg2.png", CCRect(240,130,1,1), CCSizeMake(self.bgSize.width-20, 133), {anchorCcp=ccp(0.5,1)})
        local bkgCH=XXL_getH(bkg)*0.5
        local price=cfg.price
        local wx=self.bgSize.width*0.8
        XXL_getSp(bkg, ccp(10,bkgCH), "xxl_p_useItem"..j..".png", {anchorCcp=ccp(0,0.5)})
        XXL_getLb(bkg, ccp(120,bkgCH+25), getlocal("xxl_fight_item_name"..j), 22, {anchorCcp=ccp(0,0)})
        -- XXL_getWrapLb(bkg, ccp(120,bkgCH-5), getlocal("xxl_fight_item_desc"..j), 22, {anchorCcp=ccp(0,1)})
        XXL_getWrapLb(bkg, ccp(120,bkgCH+5), getlocal("xxl_fight_item_desc"..j, {sxrpgCfg.toolList[j].value}), G_getLS(20,16), 200, {anchorCcp=ccp(0, 1), lbType="left"})

        if itemTb[j]<cfg.carryLimit then
            local function buyHandler( ... )
                local function buyFun()
                    local costNum=price
                    local function realSwitchSubTab(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.sxrpg then
                            xxlMag:ins():updateData(sData.data.sxrpg)
                            local diffGems = playerVoApi:getGems()-costNum
                            playerVoApi:setValue("gems",diffGems)
                            self.tv:reloadData()
                            eventDispatcher:dispatchEvent("xxlDialogUpdate")
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),30)
                        end
                    end
                    socketHelper:sxrpg_buyprops(j, costNum, 1, realSwitchSubTab)
                end
                G_checkGem(price, getlocal("ac_jhxg_lb4",{price}),self.layerNum,buyFun,self.close)
            end
            XXL_getSp(bkg, ccp(wx-10,bkgCH+20), "IconGold.png", {anchorCcp=ccp(1,0.5)})
            XXL_getLb(bkg, ccp(wx-10,bkgCH+20), "x"..price, 22, {anchorCcp=ccp(0,0.5)})
            XXL_getBtn(bkg, self.layerNum, ccp(wx,bkgCH-20), getlocal("buy"), "BtnCancleSmall.png","BtnCancleSmall_Down.png", buyHandler, {anchorCcp=ccp(0.5,0.5), scale=0.7})
        else
            XXL_getLb(bkg, ccp(wx-10,bkgCH), getlocal("xxl_fight_lb9"), 22, {anchorCcp=ccp(0.5,0.5)})
        end
    end
end

function xxlBuyPrpoDialog:dispose()
end