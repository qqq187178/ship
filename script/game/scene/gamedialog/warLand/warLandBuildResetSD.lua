
-- 战地孤岛 建筑拆解
warLandBuildResetSD=newSmallDialog:new()

function warLandBuildResetSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function warLandBuildResetSD:initOtherParams(params)
    if params and params.buildKey then
        self.buildKey = params.buildKey
    end
end

function warLandBuildResetSD:disposeOther()
    G_rj("public/warLand/warLand_bkg_2.png")
end

function warLandBuildResetSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    G_addSp_noPlist(self.bgLayer, "public/warLand/warLand_bkg_2.png", ccp(self.dialogWidth/2,self.dialogHeight-55), {noTouch=true,anchorCcp=ccp(0.5,1), childNum=0})

    local resetBuildKey, backNum = warLandVoApi:getBuildResetKeyAndNum(self.buildKey)
    if resetBuildKey then
        
        local curBuildSp = G_addSp(self.bgLayer, ccp(120, self.dialogHeight-180), warLandVoApi:getBuildDetailPic(self.buildKey), {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        curBuildSp:setScale(150/G_getH(curBuildSp))

        local curBuildCfg = warLandVoApi:getBuildCfg(self.buildKey)

        local lvBgSp1 = G_addSp(self.bgLayer, ccp(G_getPx(curBuildSp)-50, self.dialogHeight-255), "warLand_levelBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})

        G_addWrapLb(lvBgSp1, ccp(G_getW(lvBgSp1)/2,G_getH(lvBgSp1)/2), curBuildCfg.l, 19, G_getW(lvBgSp1), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        local nameLb1 = G_addLb(self.bgLayer, ccp(G_getPx(lvBgSp1)+35,G_getPy(lvBgSp1)-2), warLandVoApi:getBuildNameStr(self.buildKey), G_getLS(25, 20), {anchorCcp=ccp(0,0.5), childNum=1, fColor=warLandVoApi:getBuildColor(self.buildKey), boldFlag=true})

        G_addLb(self.bgLayer, ccp(G_getPx(curBuildSp),G_getPy(lvBgSp1)-45), getlocal("activity_openyear_fd_opened",{warLandVoApi:getBuildNum(self.buildKey)}), G_getLS(19, 17), {anchorCcp=ccp(0.5,0.5), childNum=1, boldFlag=true})

        G_addSp(self.bgLayer, ccp(self.dialogWidth/2, G_getPy(curBuildSp)+30), "newUI_arrow2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        local resetBuildSp = G_addSp(self.bgLayer, ccp(420, G_getPy(curBuildSp)), warLandVoApi:getBuildDetailPic(resetBuildKey), {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        resetBuildSp:setScale(150/G_getH(resetBuildSp))

        local resetBuildCfg = warLandVoApi:getBuildCfg(resetBuildKey)

        local lvBgSp2 = G_addSp(self.bgLayer, ccp(G_getPx(resetBuildSp)-50, self.dialogHeight-255), "warLand_levelBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})

        G_addWrapLb(lvBgSp2, ccp(G_getW(lvBgSp2)/2,G_getH(lvBgSp2)/2), resetBuildCfg.l, 19, G_getW(lvBgSp2), {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

        local nameLb2 = G_addLb(self.bgLayer, ccp(G_getPx(lvBgSp2)+35,G_getPy(lvBgSp2)-2), warLandVoApi:getBuildNameStr(resetBuildKey), G_getLS(25, 20), {anchorCcp=ccp(0,0.5), childNum=1, fColor=warLandVoApi:getBuildColor(resetBuildKey), boldFlag=true})

        G_addLb(self.bgLayer, ccp(G_getPx(resetBuildSp),G_getPy(lvBgSp2)-45), getlocal("activity_openyear_fd_opened",{(backNum+1)*warLandVoApi:getBuildNum(self.buildKey)}), G_getLS(17), {anchorCcp=ccp(0.5,0.5), childNum=1, boldFlag=true})

        local function btnHandler(tag)
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if tag == 11 then
                local function confirm()
                    local function rCallBack()
                        if self.parent and self.parent.refreshTv then
                            self.parent:refreshTv()
                        end
                        self:closeNew()
                    end
                    warLandVoApi:requestBuildReset(rCallBack, self.buildKey)
                end
                G_showSureAndCancle2(self.layerNum+1,getlocal("warLand_resetPrompt"),confirm)
            elseif tag == 12 then
                self:closeNew()
            end
        end
        local btnItem1, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(0,0), getlocal("warLand_reset"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5), tag=11})
        btnItem1:setPosition(self.dialogWidth/2+120, 50)

        local btnItem2 = GetButtonItem6("newUI_btn4.png",btnHandler,getlocal("cancel"),G_getLS(20,16))
        btnMenu:addChild(btnItem2)
        btnItem2:setAnchorPoint(ccp(0.5,0.5))
        btnItem2:setPosition(self.dialogWidth/2-120, 50)
        btnItem2:setTag(12)

    end
end



