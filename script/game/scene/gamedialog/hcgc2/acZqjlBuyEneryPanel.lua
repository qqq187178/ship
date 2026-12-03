acZqjlBuyEneryPanel = smallDialog:new()
function acZqjlBuyEneryPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 440

    return nc
end


function acZqjlBuyEneryPanel:dispose()
    self.thisW = nil
    self.thisH = nil
end

function acZqjlBuyEneryPanel:init(layerNum, callBack)
    
    self.layerNum = layerNum
    self.callBack=callBack

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("acZqjlBkg.png", CCRect(270, 140, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("hcgc_main_buy_enery_title"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    -- titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), closeFun)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

function acZqjlBuyEneryPanel:initTableView()
    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local iconBkg = G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-55), "acZqjlCellBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(524, 250), {anchorCcp=ccp(0.5, 1)})
    G_addSp(iconBkg, ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+20), "hcgc_icon_sp1.png", {anchorCcp=ccp(0.5,0.5)})
    local lastNum=acCfg.buyEnergyLimit-acZqjlVoApi:getBuyEneryNum()
    G_addWrapLb(iconBkg, ccp(10, G_getH(iconBkg)*0.5-66), getlocal("hcgc_main_buy_enery", {lastNum}), 22, G_getW(iconBkg)-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=ccc3(0,0,0)})

    local eneryNum=acZqjlVoApi:getEneryNum()
    local buyNum=acZqjlVoApi:getBuyEneryNum()
    local costNum=acCfg.buyEnergyCost[buyNum+1]

    local function buyFun()
        -- if eneryNum>0 then
        --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_main_title_tips_buyEnery1"),30)
        -- else
        if buyNum>=acCfg.buyEnergyLimit then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hcgc_main_title_tips_buyEnery2"),30)
        else
            local tipStr=getlocal("hcgc_main_title_tips_buyEnery3", {costNum, acCfg.buyGetEnergy})
            local function callfun()
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        acZqjlVoApi:refreshData(sData.data.zqjl)
                        acZqjlVoApi:setEneryNum(acZqjlVoApi:getEneryNum()+acCfg.buyGetEnergy) --添加体力
                        playerVoApi:setGems(playerVoApi:getGems()-costNum)
                        if self.callBack then
                            self.callBack()
                            self:close()
                        end
                    end
                end
                local cacheTb, taskInfo=acZqjlVoApi:sendCacheData()
                cacheTb.eneryNum=cacheTb.eneryNum+acCfg.buyGetEnergy
                socketHelper:zqjl_buyenergy(costNum, cacheTb, taskInfo, onRequestEnd)
            end
            local function callCloseFun()
                    self:close()
                end
            G_checkGem(costNum,tipStr,self.layerNum,callfun,callCloseFun,"acZqjlBkg.png")
        end
    end

    local btnX=self.thisW*0.5
    local gemsp=G_addSp(self.bgLayer, ccp(btnX-5,110), "IconGold.png", {anchorCcp=ccp(1,0.5)})
    G_addLb(self.bgLayer, ccp(btnX-5,110), costNum, 20, {anchorCcp=ccp(0,0.5), fColor=ccc3(0,0,0)})
    G_addBtn(self.bgLayer, self.layerNum, ccp(btnX, 35), getlocal("buy"), "newUI_btn3.png","newUI_btn3.png", buyFun, {anchorCcp=ccp(0.5,0)})
end


