
-- 贸易战 设置部队屏蔽系统小界面
tradeWarForbidSystemSD=newSmallDialog:new()

function tradeWarForbidSystemSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.oldSelectTb = nil
    nc.selectTb = {}
    nc.sysTb = tradeWarVoApi:getCanForbidSystems()
    nc.sysNum = #nc.sysTb
    nc.yDiff = 100
    nc.dialogHeight = nc.sysNum * nc.yDiff + 60

    return nc
end

function tradeWarForbidSystemSD:dispose()

end

function tradeWarForbidSystemSD:initOtherParams(params)
    if params and params.tradeData then
        self.tradeData = params.tradeData
    end

    if params and params.oldSelectTb then
        self.oldSelectTb = params.oldSelectTb
    end

    if params and params.onlyShow then
        self.onlyShow = params.onlyShow
    end

    if self.oldSelectTb ~= nil then
        for k, v in pairs(self.sysTb) do
            for kk, vv in pairs(self.oldSelectTb) do
                if G_checkIsSameNumber(v[1], vv) then
                    self.selectTb[k] = true
                end
            end
        end
    end
end

-- 关闭之前判断是否有回调处理
function tradeWarForbidSystemSD:closeNew()
    local bRet = {}
    if SizeOfTable(self.selectTb) > 0 then
        for k, v in pairs(self.selectTb) do
            local vo = self.sysTb[k]
            if vo then
                table.insert(bRet, vo[1])
            end
        end
    end

    if self.oldSelectTb and SizeOfTable(bRet) > 0 then
        local isSame = true
        if SizeOfTable(self.oldSelectTb) > SizeOfTable(bRet) then
            for k, v in pairs(self.oldSelectTb) do
                local findFlag = false
                for kk, vv in pairs(bRet) do
                    if G_checkIsSameNumber(v, vv) then
                        findFlag = true
                    end
                end
                if findFlag == false then
                    isSame = false
                end
            end
        else
            for k, v in pairs(bRet) do
                local findFlag = false
                for kk, vv in pairs(self.oldSelectTb) do
                    if G_checkIsSameNumber(v, vv) then
                        findFlag = true
                    end
                end
                if findFlag == false then
                    isSame = false
                end
            end
        end
        if isSame == true then
            self:close()
            do return end
        end
    end

    local function confirm()
        if self.closeCallBack then
            self.closeCallBack(bRet)
        end
        self:close()
    end
    if self.onlyShow == true then -- 3v3(trioWar)不许更改
        confirm()
    else
        if #bRet < tradeWarVoApi:getCfg("sysnum") then
            G_showSureAndCancle2(self.layerNum+1,getlocal("tradeWar_forbidSystemPrompt2",{tradeWarVoApi:getCfg("sysnum")}),confirm)
        else
            G_showSureAndCancle2(self.layerNum+1,getlocal("tradeWar_forbidSystemPrompt3",{tradeWarVoApi:getCfg("sysnum")}),confirm)
        end
    end
end

function tradeWarForbidSystemSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.bgLayer:setPosition(self.dialogWidth/2,G_SH/2)
    self.blackTouchCloseBg:setOpacity(255)
    self.closeBtn:removeFromParentAndCleanup(true)

    local layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    layer:setPosition(0,0)
    self.bgLayer:addChild(layer)

    local function selectHandler(p1,p2,tag)

        -- if G_checkClickEnable()==false then
        --     do return end
        -- else
        --     base.setWaitTime=G_getCurDeviceMillTime()
        -- end

        if self.onlyShow == true then
            do return end
        end

        PlayEffect(audioCfg.mouseClick)

        if G_isNull(layer) == true then
            do return end
        end

        local idx = tag - 1000

        if self.selectTb[idx] ~= true and SizeOfTable(self.selectTb) >= tradeWarVoApi:getCfg("sysnum") then
            G_showTipsDialog(getlocal("tradeWar_forbidSystemPrompt1",{tradeWarVoApi:getCfg("sysnum")}))
            do return end
        end

        local sp = tolua.cast(layer:getChildByTag(100+idx), "CCSprite")
        if sp then
            local vo = self.sysTb[idx]
            local pic
            if self.selectTb[idx] == true then
                self.selectTb[idx] = nil
                pic = 0
            else
                self.selectTb[idx] = true
                pic = 1
            end

            G_changeSprite(sp, "tradeWar_troop_"..vo[2]..pic..".png")

            local flagSp = tolua.cast(sp:getChildByTag(11), "CCSprite")
            if flagSp then
                G_changeSprite(flagSp, "tradeWar_troop_forbid"..pic..".png")
            end
        end
    end

    local posYTb = G_getIconSequencePosx(2,self.yDiff,(self.dialogHeight-60)/2,self.sysNum)
    for k, v in pairs(self.sysTb) do
        
        local pic = self.selectTb[k] == true and 1 or 0
        local btnSp = G_addSp(layer, ccp(0,self.dialogHeight-posYTb[k]+10), "tradeWar_troop_"..v[2]..pic..".png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1, tag=100+k})
        local touchSp = G_addSp(btnSp, getCenterPoint(btnSp), "tradeWar_troop_"..v[2].."0.png", {layerNum=self.layerNum, touchNum=6, anchorCcp=ccp(0.5,0.5), childNum=-1, tag=1000+k, callFun=selectHandler})
        touchSp:setVisible(false)

        G_addWrapLb(btnSp, ccp(202, 39), getlocal("tradeWar_system_"..v[2]), G_getLS(20,16), 135,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center",childNum=1})

        G_addSp(btnSp, ccp(300, 39), "tradeWar_troop_forbid"..pic..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, tag=11})
    end

    local descStr = getlocal("tradeWar_forbidSystemDesc",{tradeWarVoApi:getCfg("sysnum")})
    if self.onlyShow == true then
        descStr = getlocal("trioWar_forbidSysPrompt")
    end
    G_addWrapLb(layer, ccp(self.dialogWidth/2, 30), descStr, G_getLS(20,16), self.dialogWidth-30,{anchorCcp=ccp(0.5,0.5),lbType="left",lbTypeV="center",childNum=1,fColor=G_weakWarningColor})
    
end



