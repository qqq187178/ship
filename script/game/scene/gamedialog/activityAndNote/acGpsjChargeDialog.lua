acGpsjChargeDialog = smallDialog:new()

function acGpsjChargeDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acGpsjChargeDialog:init(layerNum,groupIndex)
    self.isTouch = false
    self.isUseAmi = true
    self.layerNum = layerNum
    self.groupIndex=groupIndex
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local function closeFun()
        self:close()
    end
    G_addScale9Sp(self.dialogLayer, ccp(G_SW*0.5, G_SH*0.5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), opacity=180, layerNum=self.layerNum+1, touchNum=2, callFun=closeFun, childNum=1})

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	self.bgLayer = G_addSp_noPlist(self.dialogLayer, "public/acGpsj/ac_gpsj_chargeBkg.png", ccp(G_SW*0.5, G_SH*0.5), {anchorCcp=ccp(0.5, 0.5), childNum=2})
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    local bkgW=G_getW(self.bgLayer)
    local bkgH=G_getH(self.bgLayer)

    local curPlatCfg = acGpsjVoApi:getPlatCfg()
    local moneyNum=G_getMoney_ac(curPlatCfg.charge[self.groupIndex])
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local costStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
    
    local function buyFun()
        local price = curPlatCfg.charge[self.groupIndex]
        local parStr=(zgmatchCfg.gpsj+price-1)
        parStr=parStr.."_"..self.groupIndex
        self:close()
        if G_curPlatName()=="0" then
            -- local function callBack()
            --     G_closeAllCommonDialog()
            -- end
            -- socketHelper:gpsj_zgTest(parStr, callBack)
        else
            G_goZeroPay(price,parStr,self.layerNum)
            G_closeAllCommonDialog()
        end
    end
    local buyBtn=G_addSp(self.bgLayer, ccp(bkgW*0.5, -20), "newYear_tthq_yellowBtn.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum+1, touchNum=5, callFun=buyFun})
    local btnLb=G_addLb(buyBtn, ccp(G_getW(buyBtn)*0.5, G_getH(buyBtn)*0.5), costStr, 22, {fColor=ccc3(76,64,40), anchorCcp=ccp(0.5,0.5)})

    local lbBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function() end)
    lbBg:setContentSize(CCSizeMake(300, 150))
    lbBg:setAnchorPoint(ccp(0, 0.5))
    lbBg:setPosition(G_getW(self.bgLayer)*0.5 - 30,G_getH(self.bgLayer) - 100 - 90)
    lbBg:setRotation(-12)
    lbBg:setOpacity(0)
    self.bgLayer:addChild(lbBg)

    local topLb1 = G_addWrapLb(lbBg, ccp(G_getW(lbBg)/2, G_getH(lbBg) - 40), getlocal("ac_gpsj_lb5"), G_getLS(24,22), G_getW(lbBg)/2, {fColor=ccc3(31,35,35), anchorCcp=ccp(1, 0.5), lbType="right"})
    local dataCfg = acGpsjVoApi:getScoreCfg(self.groupIndex)
    local retValue = dataCfg.chargeReward[self.groupIndex].chargeRate * 100 -- 返利值
    G_addLb(lbBg, ccp(topLb1:getPositionX() + 5, topLb1:getPositionY()), retValue.."%", 34, {anchorCcp=ccp(0, 0.5)})
    G_addLb(lbBg, ccp(100, 30), getlocal("ac_gpsj_lb3"), G_getLS(22, 20), {anchorCcp=ccp(0, 0.5), fColor=ccc3(31,35,35)})
end

function acGpsjChargeDialog:dispose()
    self.layerNum = nil
    self.groupIndex = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end
