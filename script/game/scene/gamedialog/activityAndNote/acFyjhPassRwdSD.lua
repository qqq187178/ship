
-- 飞鹰计划 通关奖励小界面
acFyjhPassRwdSD=newSmallDialog:new()

function acFyjhPassRwdSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acFyjhPassRwdSD:dispose()
end

function acFyjhPassRwdSD:initOtherParams(params)
    if params.chapterId then
        self.chapterId = params.chapterId
    end
    if params.mapId then
        self.mapId = params.mapId
    end
end

function acFyjhPassRwdSD:initContent()
    self:initLayer(self.contentBg)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = { {G_getPy(self.contentBg), G_getPy(self.contentBg)-G_getH(self.contentBg)}, 6}
end

function acFyjhPassRwdSD:initLayer(layer)

    -- local headerBg = G_addScale9Sp(layer, ccp(self.conW/2, self.conH-10), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(self.conW-16,30), {anchorCcp=ccp(0.5,1), childNum=1})

    G_addWrapLb(self.contentBg, ccp(self.conW/2,self.conH-35), getlocal("ac_fyjh_mapName",{self.chapterId}), G_getLS(30,26), self.conW-30, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_newYellowColor})

    local costFontLb = G_addWrapLb(self.contentBg, ccp(self.conW/2,self.conH-90), getlocal("ac_fyjh_mapCost"), G_getLS(22,18), 200, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

    local costItem = acFyjhVoApi:getCostItem()

    local itemSp = G_addItem(self.contentBg, self.layerNum, ccp(G_getPx(costFontLb)-5,G_getPy(costFontLb)), 40, costItem, {anchorCcp=ccp(0,0.5),touchNum=6,childNum=1,isHideInfoPanelNum=true,isNoBg=true})

    G_addWrapLb(self.contentBg, ccp(G_getPx(itemSp)+40,G_getPy(itemSp)), acFyjhVoApi:getCurMapOpenNum(), G_getLS(22,18), 200, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=G_weakWarningColor})

    local scoreFontLb = G_addWrapLb(self.contentBg, ccp(G_getPx(costFontLb),G_getPy(costFontLb)-40), getlocal("serverwar_get_point"), G_getLS(22,18), G_getW(costFontLb), {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center"})

    local scoreNum = acFyjhVoApi:getMapPassScore(self.mapId)
    G_addWrapLb(self.contentBg, ccp(G_getPx(scoreFontLb),G_getPy(scoreFontLb)), scoreNum, G_getLS(22,18), 200, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=G_weakWarningColor})

    local staticRwdTvBgSp = G_addScale9Sp(self.contentBg, ccp(self.conW*0.5, self.conH-185), "newUI_bkg6.png", CCRect(14, 14, 1, 1), CCSizeMake(self.conW-10, 130), {anchorCcp=ccp(0.5,1), childNum=1})
    local staticTitleBgSp = G_addSp(staticRwdTvBgSp, ccp(G_getW(staticRwdTvBgSp)*0.5,G_getH(staticRwdTvBgSp)), "newUI_titleBkg3.png", {noTouch=true,childNum=1,anchorCcp=ccp(0.5,1)})
    G_addWrapLb(staticTitleBgSp, ccp(G_getW(staticTitleBgSp)*0.5,G_getH(staticTitleBgSp)/2), getlocal("activity_wheelFortune4_reward"), G_getLS(20,16), G_getW(staticTitleBgSp)-60, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local staticRwdTb = FormatItem(acFyjhVoApi:getMapPassRwd(self.mapId),nil,true)
    local oneRowNum = 6
    local cellNum = math.ceil(SizeOfTable(staticRwdTb)/oneRowNum)
    local cellHeight = 85
    local posXTb = G_getIconSequencePosx(2,cellHeight,G_getW(staticRwdTvBgSp)/2,#staticRwdTb)
    local posY = G_getH(staticRwdTvBgSp)-40
    for k, v in pairs(staticRwdTb) do
        G_addItem(staticRwdTvBgSp, self.layerNum, ccp(posXTb[(k-1)%oneRowNum+1],posY-math.floor((k-1)/oneRowNum)*cellHeight), cellHeight-10, v, {anchorCcp=ccp(0.5,1),touchNum=7,childNum=1,showFdj=true,isHideInfoPanelNum=true,isShowNum=true})
    end

    local function clickBtnHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function enterCallBack()
            local layerNum = self.layerNum
            if self.parent then
                layerNum = self.parent.layerNum or layerNum
                self.parent:close()
            end
            self:close()
            acFyjhVoApi:showGameDialog(layerNum)
        end
        acFyjhVoApi:requestEnter(enterCallBack)
    end
    local btnItem = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), getlocal("ac_fyjh_nextMap"), "newUI_btn5.png","newUI_btn5.png", clickBtnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=8})
    btnItem:setAnchorPoint(ccp(0.5,0.5))
    btnItem:setPosition(self.conW/2, 50)
end

-- 关闭之前判断是否有回调处理
function acFyjhPassRwdSD:closeNew()
    if self.parent and self.parent.close then
        self.parent:close()
    end
    self:close()
end


