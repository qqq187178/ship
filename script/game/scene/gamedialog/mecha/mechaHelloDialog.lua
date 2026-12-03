
-- 灭世机甲 主界面
mechaHelloDialog=commonDialog:new()

function mechaHelloDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectCellIdx = nil

    G_ap("public/mecha/mechaImage")
    G_ap("public/mecha/mechaImage_btnEffect")
    mechaVoApi:loadBodyMechaImage(mechaVoApi:getBuildShowMechaId())
    
    return nc
end

function mechaHelloDialog:dispose()
    eventDispatcher:removeEventListener("mecha.hello.refresh",self.refreshListener)
    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rp("public/mecha/mechaImage")
    G_rp("public/mecha/mechaImage_btnEffect")
    G_rj("public/mecha/mecha_main_bkg.jpg")
    mechaVoApi:removeBodyMechaImage(mechaVoApi:getBuildShowMechaId())
end

function mechaHelloDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self:initContent()
    base:addNeedRefresh(self)
end

function mechaHelloDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/mecha/mecha_main_bkg.jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})

    local function clickMechaHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        mechaVoApi:showMainDialog(self.layerNum+1)
    end

    local selectMechaSp = mechaVoApi:getMechaBody(mechaVoApi:getBuildShowMechaId(),self.contentBg,ccp(G_SW/2, G_SH/2),clickMechaHandler,self.layerNum,3)

    local bottomBg = G_addScale9Sp(self.contentBg, ccp(0,0), "mecha_helloBottomBg.png", CCRect(0, 0, 30, 127), CCSizeMake(G_SW, 127), {layerNum=self.layerNum, touchNum=5, anchorCcp=ccp(0,0), childNum=1})  

    local shopRedSp
    local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 14 then
            mechaVoApi:showControlDialog(self.layerNum+1)
        elseif tag == 15 then
            mechaVoApi:showCpuDialog(self.layerNum+1)
        elseif tag == 16 then
            local function existCallFunc()
                -- 刷新近海域红点
                if G_isNull(shopRedSp) == false then
                    local showFlag = mechaGameVoApi:checkShowShopRed()
                    shopRedSp:setVisible(showFlag == true)
                end
            end
            mechaGameVoApi:showMainDialog(self.layerNum+1, existCallFunc)
        end
    end

    local posXTb = G_getIconSequencePosx(2,G_SW/3,G_SW/2,3)
    for i=1,3,1 do
        local btnStr = getlocal("mecha_func_btn"..(3+i))
        local btnItem = G_addSp(bottomBg, ccp(posXTb[i], G_getH(bottomBg)/2), "mecha_funcBtnBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        local touchSp = G_addSp(btnItem, getCenterPoint(btnItem), "mecha_funcBtnBg.png", {tag=13+i, layerNum=self.layerNum, touchNum=6, callFun=clickHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
        touchSp:setVisible(false)
        G_addWrapLb(btnItem, ccp(111,G_getH(btnItem)/2), btnStr, G_getLS(20,16), 75, {fColor=G_newGoldColor, anchorCcp=ccp(0.5,0.5), childNum=3, lbType="center", lbTypeV="center"})
        local btnSp = G_addSp(btnItem, ccp(35,G_getH(btnItem)/2), "mecha_funcBtn_"..(3+i)..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        G_addOneEff(btnSp, ccp(G_getW(btnSp)/2, G_getH(btnSp)/2+12), 10, "mecha_btn"..(3+i).."_", {childNum=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        if i == 1 then
            self.controlBtnItem = btnItem
        end
        if i == 3 then
            shopRedSp = G_addSp(btnItem, ccp(G_getW(btnItem), 50), "newNumBg.png", {anchorCcp=ccp(0.5, 0.5), scale=0.8, noTouch=true})
            local showFlag = mechaGameVoApi:checkShowShopRed()
            shopRedSp:setVisible(showFlag == true)
        end
    end

    local function refreshListener(event,data)
        if self:checkCanRefresh() then
            if G_isNull(selectMechaSp) ==  false then
                selectMechaSp:removeFromParentAndCleanup(true)
                selectMechaSp = nil

                selectMechaSp = mechaVoApi:getMechaBody(mechaVoApi:getBuildShowMechaId(),self.contentBg,ccp(G_SW/2, G_SH/2),clickMechaHandler,self.layerNum,6)
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("mecha.hello.refresh",refreshListener)
end

function mechaHelloDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    if mechaVoApi:checkControlOpen() == true then
        if G_isNull(self.controlBtnItem) == false then
            if mechaVoApi:checkControlCanUpgrade() == true then
                G_addRedPointSp(self.controlBtnItem,ccp(153,52))
            else
                G_removeRedPointSp(self.controlBtnItem)
            end
        end
    end
end

function mechaHelloDialog:initTableView()
    
end