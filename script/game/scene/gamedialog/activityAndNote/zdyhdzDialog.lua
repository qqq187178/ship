zdyhdzDialog = commonDialog:new()

function zdyhdzDialog:new(version,layerNum)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.version = tonumber(version)
    self.bgLayer = nil
    self.layerNum = layerNum

    G_ap("public/zdyhdz/zdyhdz_icon") -- 图标
    G_ap("public/zdyhdz/zdyhdzImage1") -- 图标背景
    G_ap("public/acGroupImages/acGroup_enterIcon")

    return nc;
end

function zdyhdzDialog:initTableView()
    if(self.bgLayer == nil) or (self.version == nil)then
        return
    end
    self.panelLineBg:setVisible(false)
   
    local zdyhdzCfg = zdyhdzVoApi:getCfg()
    G_addSp_noPlist(self.bgLayer, "public/zdyhdz/"..zdyhdzCfg.groupList[self.version].mBg, ccp(G_SW/2,G_SH-80), {anchorCcp=ccp(0.5,1), childNum=1})

    G_addSp(self.bgLayer, ccp(G_SW/2,0), "acGroup_bg1.png", {anchorCcp=ccp(0.5,0), childNum=1})
    self:showOther()
end

function zdyhdzDialog:showOther()
    if self.rNode ~= nil then
        self.rNode:removeFromParentAndCleanup(true)
        self.rNode = nil
    end
    self.rNode = CCNode:create()
    self.rNode:setPosition(0,0)
    self.bgLayer:addChild(self.rNode,2)

    self.redPointTb = {}
    local zdyhdzCfg = zdyhdzVoApi:getCfg()
    local groupCfg = zdyhdzCfg.groupList[self.version]
    local acTb = zdyhdzCfg.acList[self.version]

    for k, v in pairs(acTb) do --处理活动入口的坐标
        local anchorCcp,flipX
        local ePosX,ePosY
        local closeFlag = false
        if groupCfg.showType == 1 then
            local eSpace = 10
            if k % 2 == 1 then
                anchorCcp = ccp(0,0.5)
                flipX = false
                ePosX = eSpace
            else
                anchorCcp = ccp(1,0.5)
                flipX = true
                ePosX = G_SW - eSpace
            end
            ePosY = G_SH - 400 - math.ceil(k / 2) * 110
            if G_isIpaid()==true then
                ePosY = ePosY - 150
            end
            print(ePosY)
        elseif groupCfg.showType == 2 then
            anchorCcp = ccp(0.5,0.5)
            ePosY = G_SH - 350 - math.ceil(k / 3) * 215
            local eSpace = 200
            local posXTb = {
                [0] = G_SW/2 - eSpace,
                [1] = G_SW/2,
                [2] = G_SW/2 + eSpace,
            }
            ePosX = posXTb[k % 3]
        elseif groupCfg.showType == 3 then
            anchorCcp = ccp(0.5,0.5)
            local posTb = {ccp(120,G_SH-500),ccp(197,G_SH-630),ccp(280,G_SH-500),ccp(360,G_SH-630),ccp(440,G_SH-500),ccp(520,G_SH-630),}
            ePosX = posTb[k].x
            ePosY = posTb[k].y
        elseif groupCfg.showType == 4 then
            anchorCcp = ccp(0.5,0.5)
            local posTb = {ccp(G_SW/2,G_SH-720),ccp(G_SW/2-95,G_SH-580),ccp(G_SW/2+95,G_SH-580),ccp(G_SW/2+195,G_SH-720),ccp(G_SW/2+95,G_SH-860),ccp(G_SW/2-95,G_SH-860),ccp(G_SW/2-195,G_SH-720)}
            ePosX = posTb[k].x
            ePosY = posTb[k].y
        elseif groupCfg.showType == 6 then
            anchorCcp = ccp(0.5,0.5)
            local posTb = {ccp(G_SW/2-100,G_SH-580),ccp(G_SW/2+100,G_SH-580),ccp(G_SW/2-205,G_SH-720),ccp(G_SW/2,G_SH-720),ccp(G_SW/2+205,G_SH-720)}
            ePosX = posTb[k].x
            ePosY = posTb[k].y
        end

        local function enterAC()
            local showTitleKey = v.title[1]
            if G_isGermony() and SizeOfTable(v.title) > 1 then
                showTitleKey = v.title[2]
            end
            local sFlag = self:showDialog(v.acCfg,v.cfg,showTitleKey)
            if closeFlag and sFlag then
                self:close()
            end
        end
        if groupCfg.showType == 6 and G_isIPad(1,2) == 1 then
        else
            ePosY = ePosY + G_is5x(0,320)
        end
        local enterBg = G_addSp(self.rNode, ccp(ePosX,ePosY), groupCfg.titleBg, {callFun = enterAC,layerNum=self.layerNum, touchNum = 5,anchorCcp=anchorCcp, childNum=1, flipX=flipX})

        local acIconPos,acIconScale,acTitlePos,acTitleFSize,acTitleW,acTitleParent,redPointPos,redPointSize,redPointParent
        if groupCfg.showType == 1 then
            if k % 2 == 1 then
                acIconPos = ccp(77.5,G_getH(enterBg)/2)
                acTitlePos = ccp(210,G_getH(enterBg)/2)
                acTitleW = G_getW(enterBg) - 150
            else
                acIconPos = ccp(G_getW(enterBg) - 77.5,G_getH(enterBg)/2)
                acTitlePos = ccp(G_getW(enterBg) - 210,G_getH(enterBg)/2)
                acTitleW = G_getW(enterBg) - 150
            end
            acIconScale = 1
            acTitleParent = enterBg
            acTitleFSize = G_getLS(20,18)
            redPointParent = enterBg
            redPointPos = ccpAdd(ccp(20,25),acIconPos)
        elseif groupCfg.showType == 2 then
            acIconPos = ccp(G_getW(enterBg)/2,G_getH(enterBg)/2)
            acIconScale = 1
            acTitlePos = ccpAdd(ccp(0,-55),ccp(ePosX,ePosY))
            acTitleParent = self.rNode
            acTitleFSize = G_getLS(20,18)
            acTitleW = G_getW(enterBg)
            redPointParent = self.rNode
            redPointPos = ccpAdd(ccp(45,55),ccp(ePosX,ePosY))
        elseif groupCfg.showType == 3 then
            acIconPos = ccp(G_getW(enterBg)/2,G_getH(enterBg)/2)
            acIconScale = 1
            acTitlePos = ccpAdd(ccp(0,-55),ccp(ePosX,ePosY))
            acTitleParent = self.rNode
            acTitleFSize = G_getLS(20,18)
            acTitleW = G_getW(enterBg)
            redPointParent = self.rNode
            redPointPos = ccpAdd(ccp(45,55),ccp(ePosX,ePosY))
        elseif groupCfg.showType == 4 then
            acIconPos = ccp(G_getW(enterBg)/2,G_getH(enterBg)/2)
            acIconScale = 1
            acTitlePos = ccpAdd(ccp(0,-55),ccp(ePosX,ePosY))
            acTitleParent = self.rNode
            acTitleFSize = G_getLS(20,18)
            acTitleW = G_getW(enterBg)
            redPointParent = self.rNode
            redPointPos = ccpAdd(ccp(45,55),ccp(ePosX,ePosY))
        elseif groupCfg.showType == 6 then
            acIconPos = ccp(G_getW(enterBg)/2,G_getH(enterBg)/2+15)
            acIconScale = 1
            acTitlePos = ccpAdd(ccp(0,-50),ccp(ePosX,ePosY))
            acTitleParent = self.rNode
            acTitleFSize = G_getLS(20,18)
            acTitleW = G_getW(enterBg)
            redPointParent = self.rNode
            redPointPos = ccpAdd(ccp(40,50),ccp(ePosX,ePosY))
        end

        G_addSp(enterBg, acIconPos, v.icon, {anchorCcp=ccp(0.5,0.5), childNum=1, scale=acIconScale})
        local titleKey = v.title[1]
        if G_isGermony() and SizeOfTable(v.title) > 1 then
            titleKey = v.title[2]
        end
        G_addWrapLb(acTitleParent, acTitlePos, getlocal(titleKey), acTitleFSize, acTitleW, {anchorCcp=ccp(0.5,0.5),lbType="center",childNum=5})
        self.redPointTb[v.acCfg] = G_addSp(redPointParent, redPointPos, "newNumBg.png", {anchorCcp=ccp(0.5,0.5), scale=acIconScale,childNum=4})
    end

    self:checkRedPoint()

end

function zdyhdzDialog:checkRedPoint()
    if self.redPointTb then
        for k, v in pairs(self.redPointTb) do
            if v and v.setVisible then
                v:setVisible(false)
                local acKey = k

                local activityVo = activityVoApi:getActivityVo(acKey)
                if activityVo and activityVoApi:isStart(activityVo) == true then
                    local voApi = activityVoApi:getVoApiByType(acKey)
                    if voApi and voApi.canReward then
                        v:setVisible(voApi:canReward())
                    end
                end
            end
        end
    end
end

function zdyhdzDialog:showDialog(acKey,acVer,titleKey)
    if acKey == "tjlb" then
        if tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit then
            if (playerVoApi:getPlayerLevel() < tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit) then
                G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {tjlbCfg["cfg"..(tjlbCfg.curVer)].levelLimit}))
                do return end
            end
        end
        mainUiQuickBtn:showDailyHappy("tjlb",self.layerNum + 1)
    else
        local activityVo = activityVoApi:getActivityVo(acKey)
        if activityVo and activityVo.acCfg and activityVo.acCfg.levelLimit then
            if (playerVoApi:getPlayerLevel() < activityVo.acCfg.levelLimit) then
                G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {activityVo.acCfg.levelLimit}))
                do return end
            end
        end
        local compareVersion
        if activityVo then
            compareVersion = activityVo.version
            if acKey == "hhjj" or acKey == "ycy" then
                compareVersion = activityVo.cfgVersion
            end
        end
        if acKey == "openyear2024" then
            if acOpenyearVoApi then
                acOpenyearVoApi:setActiveName(acKey)
                local function callFunc()
                    self:checkRedPoint()
                end
                acOpenyearVoApi:showDialog(self.layerNum+1, callFunc, titleKey)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
            end
        else
            if activityVo and compareVersion and activityVoApi:isStart(activityVo) == true and ((#acVer == 2 and (compareVersion >= acVer[1] or compareVersion <= acVer[2])) or (#acVer == 1 and compareVersion == acVer[1])) then
                local voApi = activityVoApi:getVoApiByType(acKey)
                if voApi and voApi.showDialog then
                    local function callFunc()
                        self:checkRedPoint()
                    end
                    voApi:showDialog(self.layerNum+1, callFunc, titleKey)
                    return true
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
            end
        end
        
    end
    return false
end

function zdyhdzDialog:updateUI()
    self:showOther()
end

function zdyhdzDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    G_rp("public/zdyhdz/zdyhdz_icon")
    G_rp("public/zdyhdz/zdyhdzImage1")
    G_rp("public/acGroupImages/acGroup_enterIcon")

end
