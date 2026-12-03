crazytankStudySD=newSmallDialog:new()

function crazytankStudySD:new()
    local nc={
        tabIdx = 1,
        curSelType = "tree", --tree或skill
        curSelID = 1,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function crazytankStudySD:initContent()
	base:addNeedRefresh(self)

    crazytankVoApi:addShowedDialog(self)
    crazytankMineVoApi:setStudyDialogIsShow(true)
    G_addSp_noPlist(self.bgLayer, "public/crazytank/ctms_banner.jpg", ccp(G_getW(self.bgLayer)/2, G_getH(self.bgLayer)-50), {anchorCcp = ccp(0.5, 1), childNum = 4})

    self.groupLockTb = {}
    self:formatCfg()
    self.treeGroupNum=#self.treeCfg

    --正在研究的技能信息显示
    local skillID = crazytankMineVoApi:getUnderStudySkillID()
    if skillID then
        self.curSelID = skillID
        self.curSelType = "tree"
    else
        
        for k, v in pairs(crazytankMineVoApi:getCfg().region) do
            local flag = crazytankMineVoApi:isGroupUnlock(k)
            if flag then
                self.newGroupId = k
                self.curSelID = self.treeCfg[k][1].id
                self.curSelType = "tree"
            end
        end
    end

    self.cellHeightTb = {}
    self.tvHeight = 300
    local function getCellHFun(idx)
        local columnNum = 0
        for k, v in pairs(self.treeCfg[idx+1]) do
            if v.pos[1] > columnNum then
                columnNum = v.pos[1]
            end
        end
        local height = columnNum * 100

        self.cellHeightTb[idx + 1] = height

        return height
    end
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,365), self.layerNum, CCSizeMake(G_getW(self.bgLayer), self.tvHeight), callFun, callFun2, cellH, self.treeGroupNum, {anchorPoint=ccp(0,0),childNum = 5,touchNum=4,getCellHFun=getCellHFun})

    local function showSD()
        crazytankMineVoApi:showMineAttrsDialog(self.layerNum + 1)
    end
    local allAttsEntry = G_addSp3(self.bgLayer, ccp(10, self.bgSize.height - 78), "crazywks_allAtts.png", {anchorCcp = ccp(0,0.5),scale = 1.0,childNum = 10,callFun = showSD,layerNum = self.layerNum,touchNum = 5})
    G_addLb(allAttsEntry, ccp(G_getW(allAttsEntry) * 0.5,10), getlocal("crazytank_attributes"), G_getLS(18,16), {anchorCcp = ccp(0.5, 1), fColor = G_ColorWhite })

    --资源
    self.diamondNum = crazytankVoApi:getPropNum("p38")
    self.goldNum = crazytankVoApi:getPropNum("p33") --金矿
    self.silverNum = crazytankVoApi:getPropNum("p32") --银矿

    local resNode = CCNode:create()
    resNode:setContentSize(CCSizeMake(self.bgSize.width, 36))
    resNode:setAnchorPoint(ccp(0.5, 0.5))
    resNode:setPosition(self.bgSize.width * 0.5, self.bgSize.height - 78)
    self.bgLayer:addChild(resNode, 10)
    
    local fontSize = 20
    local resW, resH = 90, 32
    local spx, rvx = 0, resW * 0.5
    --钻石
    local pos1 = ccp(235, G_getH(resNode) * 0.5)

    local diamondBg = G_addScale9Sp2(resNode, pos1, "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(resW, resH), {anchorCcp = Anchor.MiddleCenter})
    local diamondSp = G_addSp3(diamondBg, ccp(spx, resH * 0.5), "crazytank_p38.png", { scale = 0.35, anchorCcp = ccp(0.5, 0.5)})
    self.diamondNumLb = G_addLb(diamondBg, ccp(rvx, resH * 0.5), FormatNumber(self.diamondNum), fontSize, 
                    {anchorCcp = ccp(0.5, 0.5), bold = true, fColor = G_ColorWhite })
    --金矿
    local pos2 = ccp(pos1.x + 120, pos1.y)
    
    local goldBg = G_addScale9Sp2(resNode, pos2, "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(resW, resH), {anchorCcp = Anchor.MiddleCenter})
    local goldSp = G_addSp3(goldBg, ccp(spx, resH * 0.5), "crazytank_p33.png", { scale = 0.38, anchorCcp = ccp(0.5, 0.5)})
    self.goldNumLb = G_addLb(goldBg, ccp(rvx, resH * 0.5), FormatNumber(self.goldNum), fontSize, 
                {anchorCcp = ccp(0.5, 0.5), bold = true, fColor = G_ColorWhite })
    --银矿
    local pos3 = ccp(pos2.x + 120, pos2.y)

    local silverBg = G_addScale9Sp2(resNode, pos3, "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(resW, resH), {anchorCcp = Anchor.MiddleCenter})
    local silverSp = G_addSp3(silverBg, ccp(spx, resH * 0.5), "crazytank_p32.png", {scale = 0.38, anchorCcp = ccp(0.5, 0.5)})
    self.silverNumLb = G_addLb(silverBg, ccp(rvx, resH * 0.5), FormatNumber(self.silverNum), fontSize, 
                {anchorCcp = ccp(0.5, 0.5), bold = true, fColor = G_ColorWhite })

    self:refresh()

    if skillID then
        self:showUnderStudyInfo()
        self:tvRecordPoint(skillID)
    else
        self:tvRecordPoint()
    end

    crazytankMineVoApi:checkSkillStudyFinishedShow(self.layerNum + 2)

    --合成规则
    local infoBtn = G_addMenuInfo2(self.bgLayer, self.layerNum, ccp(G_getPx(self.titleLb) + G_getW(self.titleLb) + 35, self.bgSize.height - 25), {}, nil, 0.8, G_getLS(22, 22), function ()

        local petsus = crazytankVoApi:getPetCfg().petsus
        local strTb, formatTb = {}, {}
        for k = 1, 4 do
            local args, format = {}, {}
            table.insert(strTb, getlocal(string.format("crazytank_mine_studyTip%d", k), args))
            -- table.insert(formatTb, format)
        end
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("crazypet_compose_ruleTitle"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 4, zorder = 5})


    self.refreshListener = function (event, data)
        if action == "skill.attribute.exchange" then
            self:refresh()
            do return end
        end
        self:refresh()
        self:refreshUnderStudyInfo()
        self:refreshTree()
    end
    eventDispatcher:addEventListener("crazywks.refresh", self.refreshListener)


    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 295 then
        crazyTankGuideMgr:setGuideStepField(296)
        crazyTankGuideMgr:toNextStep()
    elseif not crazyTankGuideMgr:checkGuide(296) then
        crazyTankGuideMgr:setGuideStepField(296)
        crazyTankGuideMgr:showGuide(296)
    end   
end

function crazytankStudySD:refresh()
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

    self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,-15)
	self.bgLayer:addChild(self.thisNode,5)

    --资源
    self.diamondNum = crazytankVoApi:getPropNum("p38")
    self.goldNum = crazytankVoApi:getPropNum("p33") --金矿
    self.silverNum = crazytankVoApi:getPropNum("p32") --银矿
    self.diamondNumLb:setString(FormatNumber(self.diamondNum))
    self.goldNumLb:setString(FormatNumber(self.goldNum))
    self.silverNumLb:setString(FormatNumber(self.silverNum))

    --技能详情
    local studyData = crazytankMineVoApi:getVo().studyData
    local status = crazytankMineVoApi:getSkillStudyState(self.curSelID,self.curSelType)
    local unlock = crazytankMineVoApi:getSkillUnlockStateByID(self.curSelID,self.curSelType)

    self.skillInfoH = 360

    local skillCfg,refreshCfg
    local skillBgPic,skillPic,skillPosX,skillPosY,skillMarkPic
    if self.curSelType == "tree" then
        skillCfg = crazytankMineVoApi:getStudyCfg()[self.curSelID]
        skillBgPic = "crazywks_buffBgc_"..skillCfg.ra..".png"
        skillPic = "crazywks_buff_"..skillCfg.buff..".png"
        skillPosX = 260
        skillPosY = 195
        if unlock == 0 then
            skillBgPic = "crazywks_buffBgc_1.png"
            skillMarkPic = "crazywks_buffBgc_mark.png"
        end
    elseif self.curSelType == "skill" then
        skillCfg = crazytankMineVoApi:getCfg().region[self.curSelID]
        refreshCfg = crazytankMineVoApi:getCfg().ref[self.curSelID]
        skillBgPic = "crazywks_buffBgs_"..skillCfg.ra..".png"
        skillPic = ((crazytankMineVoApi:getSkillTypeByID(skillCfg.id) == 0) and "crazywks_buff.png" or "crazywks_anti.png")
        skillPosX = 60
        skillPosY = 140
        if unlock == 0 then
            skillBgPic = "crazywks_buffBgs_1.png"
            skillMarkPic = "crazywks_buffBgs_mark.png"
        end
    end

    local dBg = G_addScale9Sp2(self.thisNode, ccp(G_getW(self.bgLayer) * 0.5,30), "crazywks_s9bg1.png", CCRect(10, 10, 1, 1), CCSizeMake(530, self.skillInfoH), {anchorCcp = ccp(0.5,0), opacity = 255,zorder=0,layerNum=self.layerNum,touchNum=5})    
    local name, color = crazytankMineVoApi:getSkillNameAndColor(self.curSelID,self.curSelType)
    local nameLb = G_addLb(dBg, ccp(G_getW(dBg) * 0.5,G_getH(dBg)-5), name, G_getLS(18,16), {anchorCcp = ccp(0.5, 1), fColor = color })
    local bg1 = G_addScale9Sp2(dBg, ccp(G_getW(dBg) * 0.5, G_getPy(nameLb) - G_getH(nameLb) - 5), "crazywks_s9bg2.png", CCRect(10, 10, 1, 1), CCSizeMake(520, 250), {anchorCcp = ccp(0.5, 1), opacity = 255,zorder=0})

    if self.curSelType == "tree" then
        G_addSp3(bg1, ccp(G_getW(bg1) * 0.5, G_getH(bg1)), "crazywks_skill_studyBg.png", {anchorCcp = ccp(0.5, 1), noTouch = true})
    end

    local skillBg = G_addSp3(bg1, ccp(skillPosX,skillPosY), skillBgPic, {anchorCcp = ccp(0.5,0.5)})
    G_addSp3(skillBg, ccp(G_getW(skillBg)/2+1,G_getH(skillBg)/2-1), skillPic, {anchorCcp = ccp(0.5,0.5),scale = 1, noTouch = true})
    if unlock == 0 then
        G_addSp3(skillBg, getCenterPoint(skillBg), skillMarkPic, {anchorCcp = ccp(0.5, 0.5), noTouch = true, zorder = 2})
    end

    local maxLv = #skillCfg.costnum
    if self.curSelType == "skill" then
        maxLv = #skillCfg.costnum[1]
    end
    local skillLv = crazytankMineVoApi:getSkillLevelByID(self.curSelID,self.curSelType)

    AddProgramTimer(skillBg, ccp(G_getW(skillBg)/2,-10), 10, 11, skillLv.."/"..maxLv, "crazywks_proBg.png", "crazywks_pro.png", 11, nil, nil, nil, nil, 18)
    local ccprogress = skillBg:getChildByTag(10)
    ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
    ccprogress:setPercentage((crazytankMineVoApi:getSkillLevelByID(self.curSelID,self.curSelType)/maxLv)*100)

    local btnPosY, costPosY = 45, 60

    if self.curSelType == "tree" then
        local showBtn = false
        local buffRate = 1
        local buffTb = {"dr","gd","sd","td","zd"}
        if G_table_contains(buffTb,skillCfg.buff) then
            buffRate = 100
        end

        local arrowPosY = 60
        --技能描述部分
        local skillDescBg = G_addScale9Sp2(bg1, ccp(G_getW(bg1) * 0.5, arrowPosY + 33), "crazywks_s9bg4.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(bg1) - 40, 42), {anchorCcp = ccp(0.5, 0.5)})
        local maxSkillLv = #skillCfg.buffnum
        local curDesc = ""
        if skillLv <= 0 then
            curDesc = getlocal("crazytank_mine_skillDesc_"..skillCfg.buff,{0})
        else
            curDesc = getlocal("crazytank_mine_skillDesc_"..skillCfg.buff,{skillCfg.buffnum[skillLv]*buffRate})
        end
        local nextDesc = getlocal("decorateMax")
        if skillLv < maxSkillLv then
            nextDesc = getlocal("crazytank_mine_skillDesc_"..skillCfg.buff,{skillCfg.buffnum[skillLv+1]*buffRate})
        end

        local curDescLb = G_addWrapLb2(skillDescBg, ccp(G_getW(skillDescBg) * 0.5,G_getH(skillDescBg)/2), curDesc, G_getLS(18,16), 310,{anchorCcp = ccp(0.5, 0.5), fColor = G_ColorWhite, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
        local skillDescBg1 = G_addScale9Sp2(bg1, ccp(G_getW(bg1) * 0.5, arrowPosY - 33), "crazywks_s9bg4.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(bg1) - 40, 42), {anchorCcp = ccp(0.5, 0.5)})
        G_addWrapLb2(skillDescBg1, ccp(G_getW(skillDescBg1) * 0.5,G_getH(skillDescBg1)/2), nextDesc, G_getLS(18,16), 310,{anchorCcp = ccp(0.5, 0.5), fColor = G_ColorGreen, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
        G_addSp3(bg1, ccp(G_getW(bg1) * 0.5, arrowPosY), "crazywks_arrowD.png", {anchorCcp = ccp(0.5, 0.5)})

        if skillLv < maxSkillLv then
            local studyCostTime = crazytankMineVoApi:getSkillStudyCostTime(self.curSelID, skillLv)
            local clockSp = G_addSp3(skillBg, ccp(0, 0), "crazywks_clock.png", {anchorCcp = ccp(0,0.5),scale = 1.0,noTouch=true})
            local studyTimeLb = G_addLb(skillBg, ccp(0, 0), GetTimeStr(studyCostTime), 18, {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite })
            local width = G_getW(clockSp, true) + G_getW(studyTimeLb)
            G_setP(clockSp, ccp(G_getW(skillBg) * 0.5 - width * 0.5, -35))
            G_setP(studyTimeLb, ccp(G_getPx(clockSp) + G_getW(clockSp, true), -35))
        end

        --按钮部分
        if status == 0 or status == 4 then
            local mBtn, mMenu = G_createBotton(dBg, ccp(G_getW(dBg) * 0.5, btnPosY), {getlocal("startResearch"), G_getLS(18, 16), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)

            end, 0.7, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 1))
            mBtn:setEnabled(false)
            if unlock == 0 then
                if skillCfg.before and skillCfg.before[1] then
                    local beforeId = skillCfg.before[1]
                    G_addLb(dBg, ccp(G_getW(dBg) * 0.5, costPosY), getlocal("crazywk_skill_unlock_con1", {skillCfg.unlock}), G_getLS(18, 16), {anchorCcp = ccp(0.5, 0.5), fColor = G_ColorWhite})
                end
            end
        elseif status == 1 then
            local mBtn, mMenu = G_createBotton(dBg, ccp(G_getW(dBg) * 0.5, btnPosY), {getlocal("startResearch"), G_getLS(18, 16), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)

            end, 0.7, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 1))
            mBtn:setEnabled(false)
            
            G_addSp3(dBg, ccp(G_getW(dBg) * 0.5-10,costPosY), "crazytank_"..skillCfg.cost..".png", {anchorCcp = ccp(1,0.5),scale = 0.3})
            G_addLb(dBg, ccp(G_getW(dBg) * 0.5,costPosY),skillCfg.costnum[crazytankMineVoApi:getSkillLevelByID(self.curSelID,self.curSelType)+1] , 18, {anchorCcp = ccp(0, 0.5), fColor = G_ColorRed })
        elseif status == 2 then
            local mBtn, mMenu = G_createBotton(dBg, ccp(G_getW(dBg) * 0.5, btnPosY), {getlocal("startResearch"), G_getLS(18, 16), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)
                local function requestCallback( fn, data )
                    local ret, sData = base:checkServerData(data)
                    if ret then
                        local vo = crazytankMineVoApi:getVo()
                        vo:updateSpecialData(sData.data.crazywk)
                        crazytankVoApi:formatData(sData.data.crazytank)

                        self:refresh()
                        self:removeUnderStudyInfo()
                        self:showUnderStudyInfo()
                        self:refreshTree()
                    end
                end
                socketHelper:crazyTankMine_upgradeTree(self.curSelID,requestCallback)
            end, 0.7, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 1))            
            G_addSp3(dBg, ccp(G_getW(dBg) * 0.5-10,costPosY), "crazytank_"..skillCfg.cost..".png", {anchorCcp = ccp(1,0.5),scale = 0.3})
            G_addLb(dBg, ccp(G_getW(dBg) * 0.5-10,costPosY),skillCfg.costnum[crazytankMineVoApi:getSkillLevelByID(self.curSelID,self.curSelType)+1] , 18, {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite })
        elseif status == 3 then
            -- local mBtn, mMenu = G_createBotton(dBg, ccp(G_getW(dBg) * 0.5, 45), {getlocal("accelerateBuild"), G_getLS(18, 16), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)
            --     local function doSpeedUp(num)
            --         local function requestCallback( fn, data )
            --             local ret, sData = base:checkServerData(data)
            --             if ret then
            --                 local vo = crazytankMineVoApi:getVo()
            --                 vo:updateSpecialData(sData.data.crazywk)
            --                 crazytankVoApi:formatData(sData.data.crazytank)
    
            --                 self:refresh()
            --                 self:refreshTree()
            --             end
            --         end
            --         socketHelper:crazyTankMine_speedUpTree(self.curSelID,num,requestCallback)
            --     end
            --     local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
            --     local useTime = 0
            --     if studyData.tm and studyData.tm["t"..self.curSelID] and base.serverTime < studyData.tm["t"..self.curSelID] then
            --         crazytankSmallDialog:showMineSpeedupPropUseDialog(self.layerNum + 1, studyData.tm["t"..self.curSelID] - base.serverTime, function (result)
            --             doSpeedUp(result)
            --         end)
            --     end
                
            -- end, 0.7, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 1))            
        end
    elseif self.curSelType == "skill" then
        local showBtn = false

        local buffTb = {"dr","gd","sd","td","zd"}

        local randsx = crazytankMineVoApi:getCfg().region[self.curSelID].randsx

        local posX = 10
        local posY = G_getH(bg1) - 5
        local attriWidth, attriHeight = 380, 30
        local attriCenterPosX = G_getW(bg1) - 10 - attriWidth * 0.5

        local smallFontSize = G_getLS(18, 16)
        local buffRate = 1
        local isHasWashData = false --是否有洗练数据
        if studyData["t"..self.curSelID] and next(studyData["t"..self.curSelID]) then
            isHasWashData = true
        end
    

        local curTotal, newTotal = 0, 0
        
        for k = 1, 6 do
            local bk = randsx[k]
            buffRate = 1
            if G_table_contains(buffTb, bk) then
                buffRate = 100
            end
            local attriPosY = posY - attriHeight * 0.5 - (k - 1) * (attriHeight + 2)
            local skillDescBg = G_addScale9Sp2(bg1, ccp(attriCenterPosX, attriPosY), "crazywks_s9bg4.png", CCRect(10, 10, 1, 1), CCSizeMake(attriWidth, attriHeight), {anchorCcp = ccp(0.5, 0.5), opacity = 255,zorder=0})

            local curValue, newValue = 0, 0
            if studyData.qbf and studyData.qbf[self.curSelID] then
                curValue = (studyData.qbf[self.curSelID][bk] or 0)*buffRate
                curTotal = curTotal + curValue
            end
            if studyData["t"..self.curSelID] then
                newValue = (studyData["t"..self.curSelID][bk] or 0)*buffRate
                newTotal = newTotal + newValue
            end

            local curValueStr = getlocal(string.format("crazytank_property_%s", bk), {""}) .. string.format("%.2f", curValue * 100) .. "%"
            -- local curValueLb = G_addWrapLb2(skillDescBg, ccp(posX, G_getH(skillDescBg) * 0.5), curValueStr, smallFontSize, 160,{anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite })
            local curValueLb = G_addLb(skillDescBg, ccp(posX, G_getH(skillDescBg) * 0.5), curValueStr, smallFontSize, {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite})
            if newValue > 0 or isHasWashData == true then
                local lbColor = curValue < newValue and G_ColorGreen or G_ColorRed
                local arrowLb = G_addLb(skillDescBg, ccp(G_getPx(curValueLb) + G_getLS(180, 250), G_getPy(curValueLb)), "-->", smallFontSize, {anchorCcp = ccp(0, 0.5), fColor = lbColor })
                local newValueStr = string.format("%.2f", newValue * 100).."%"
                local newValueLb = G_addLb(skillDescBg, ccp(G_getPx(arrowLb) + G_getW(arrowLb) + 10, G_getPy(curValueLb)), newValueStr, smallFontSize, {anchorCcp = ccp(0, 0.5), fColor = lbColor })
                if self.isWashOprate and newValue > curValue then
                    local effSp = G_addSp3(skillDescBg, ccp(posX, G_getPy(curValueLb)), "crazytank_skillwash_eff1.png", {anchorCcp = ccp(0, 0.5), scale = 1, noTouch = true})
                    G_playFrame(effSp, {frmn = 8, perdelay = 0.1, frname = "crazytank_skillwash_eff", callback = function ()
                        if effSp and tolua.cast(effSp, "CCSprite") and not tolua.isnull(effSp) then
                            effSp:removeFromParentAndCleanup(true)
                            effSp = nil    
                        end
                    end})
                end
            end

            --当前没有未保存洗练的数据，且只要有一项属性值>=skillCfg.change时即可开启置换属性功能
            local isCanChange = false --是否可以置换属性
            if not isHasWashData and skillCfg.change and curValue >= skillCfg.change then
                isCanChange = true
            end

            if isCanChange then
                local changeBtn = G_addSp3(skillDescBg, ccp(posX + G_getLS(180, 250), G_getH(skillDescBg) * 0.5), "crazywks_changeBtn.png", {anchorCcp = ccp(0.5, 0.5), noTouch = true})
                G_addScale9Sp2(changeBtn, getCenterPoint(changeBtn), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(80, 30), {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

                    local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
                    crazytankSmallDialog:showSkillAttributeExchangeDialog(self.curSelID, bk, self.layerNum + 1)

                end, opacity = 0, priority = -(self.layerNum - 1) * 20 - 6})
            end
        end

        posY = posY - 6 * attriHeight - 5 * 2

        G_addSp3(bg1, ccp(attriCenterPosX, posY - 10), "crazywks_arrowD.png", {anchorCcp = ccp(0.5, 0.5),scale = 1.0})

        local skillDescBg = G_addScale9Sp2(bg1, ccp(attriCenterPosX, posY - 20 - attriHeight * 0.5), "crazywks_s9bg3.png", CCRect(10, 10, 1, 1), CCSizeMake(attriWidth, attriHeight), {anchorCcp = ccp(0.5, 0.5), opacity = 255,zorder=0})

        if skillLv >= maxLv then
            --洗练属性范围
            local v = crazytankMineVoApi:getRegionSkillAttributeUpper(self.curSelID)
            local lower = string.format("%.2f", 0.5 * v * 100).."%"
            local upper = string.format("%.2f", v * 100).."%"
            local lb1 = G_addLb(skillDescBg, ccp(posX, G_getH(skillDescBg) * 0.5), getlocal("crazytank_attri_zonge"), G_getLS(18, 16), {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite})
            local lb2 = G_addLb(skillDescBg, ccp(posX + G_getW(lb1), G_getPy(lb1)), string.format("%s-%s", lower, upper), G_getLS(18, 16), {anchorCcp = ccp(0, 0.5), fColor = G_ColorYellowPro})
            if isHasWashData then
                local fColor = G_ColorRed
                local str = string.format("%.2f", newTotal * 100).."%"
                local lb3 = G_addLb(skillDescBg, ccp(G_getPx(lb2) + G_getW(lb2) + 5, G_getPy(lb2)), string.format(" (%s)", str), G_getLS(18, 16), {anchorCcp = ccp(0, 0.5), fColor = newTotal > curTotal and G_ColorGreen or G_ColorRed})
            end
        else
            --升级全属性加成显示
            local addValueStr = " +" .. (skillCfg.randsxrange * 100) .. "%"
            local lb1 = G_addLb(skillDescBg, ccp(posX, G_getH(skillDescBg) * 0.5), getlocal("crazytank_minskill_alltri"), G_getLS(18, 16), {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite})
            local lb2 = G_addLb(skillDescBg, ccp(posX + G_getW(lb1), G_getPy(lb1)), addValueStr, G_getLS(18, 16), {anchorCcp = ccp(0, 0.5), fColor = G_ColorGreen})
        end

        --按钮部分
        function showRefreshBtn(offsetX)
            offsetX = offsetX or 120
            local mBtn, mMenu = G_createBotton(dBg, ccp(G_getW(dBg) * 0.5 + offsetX, btnPosY), {getlocal("crazytank_mine_study_lb3"), G_getLS(18, 16), G_ColorBlack}, "crazytank_newBtn1.png", "crazytank_newBtn1_Down.png", "crazytank_newBtn1.png", function (...)
                local function requestCallback( fn, data )
                    local ret, sData = base:checkServerData(data)
                    if ret then
                        local vo = crazytankMineVoApi:getVo()
                        vo:updateSpecialData(sData.data.crazywk)
                        crazytankVoApi:formatData(sData.data.crazytank)

                        self.isWashOprate = true

                        self:refresh()
                        self:refreshTree()
                    end
                end
                socketHelper:crazyTankMine_refreshQSkill(self.curSelID,requestCallback)
            end, 0.7, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 1))
            
            local skillLv = crazytankMineVoApi:getSkillLevelByID(self.curSelID,self.curSelType)
            local regionlv = crazytankMineVoApi:getCfg().regionlv --洗练解锁等级
            local refreshCost = refreshCfg.costnum[skillLv]
            local ownNum = crazytankVoApi:getPropNum(refreshCfg.cost)

            if skillLv < regionlv then
                mBtn:setEnabled(false)
                G_addLb(dBg, ccp(G_getW(dBg) * 0.5+offsetX,costPosY), getlocal("crazytank_mine_study_lb4",{regionlv}), G_getLS(18,16), {anchorCcp = ccp(0.5, 0.5), fColor = G_ColorWhite })
            elseif refreshCost > ownNum then
                mBtn:setEnabled(false)
                G_addSp3(dBg, ccp(G_getW(dBg) * 0.5+offsetX-10,costPosY), "crazytank_"..refreshCfg.cost..".png", {anchorCcp = ccp(1,0.5),scale = 0.3})
                G_addLb(dBg, ccp(G_getW(dBg) * 0.5+offsetX,costPosY), refreshCost, 18, {anchorCcp = ccp(0, 0.5), fColor = G_ColorRed })
            else
                G_addSp3(dBg, ccp(G_getW(dBg) * 0.5+offsetX-10,costPosY), "crazytank_"..refreshCfg.cost..".png", {anchorCcp = ccp(1,0.5),scale = 0.3})
                G_addLb(dBg, ccp(G_getW(dBg) * 0.5+offsetX,costPosY), refreshCost, 18, {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite })
            end
        end
        if status == 0 then
            local mBtn, mMenu = G_createBotton(dBg, ccp(G_getW(dBg) * 0.5, btnPosY), {getlocal("upgradeBuild"), G_getLS(18, 16), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)

            end, 0.7, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 1))
            mBtn:setEnabled(false)
            if unlock == 0 then
                local temp1,temp2 = crazytankMineVoApi:getSkillUnlockStateByID(self.curSelID,self.curSelType)
                G_addLb(dBg, ccp(G_getW(dBg) * 0.5, costPosY), getlocal("crazytank_mine_study_lb2",{temp2,skillCfg.unlock}), G_getLS(18,16), {anchorCcp = ccp(0.5, 0.5), fColor = G_ColorWhite })
            -- else
            --     mMenu:setPositionX(G_getW(dBg) * 0.5 - 120)
            --     showRefreshBtn()
            end
        elseif status == 1 or status == 2 or status == 4 then
            if status == 4 then
                showRefreshBtn(0)
            else
                local mBtn, mMenu = G_createBotton(dBg, ccp(G_getW(dBg) * 0.5, btnPosY), {getlocal("upgradeBuild"), G_getLS(18, 16), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)

                    local function requestCallback( fn, data )
                        local ret, sData = base:checkServerData(data)
                        if ret then
                            local vo = crazytankMineVoApi:getVo()
                            vo:updateSpecialData(sData.data.crazywk)
                            crazytankVoApi:formatData(sData.data.crazytank)

                            if self:checkHasGroupUnlock() then
                                self:showGroupUnlockEffect(function ( ... )
                                    self:refresh()
                                    self:refreshTree()
                                end)
                            else
                                self:refresh()
                                self:refreshTree()
                            end
                        end
                    end
                    socketHelper:crazyTankMine_upgradeQSkill(self.curSelID,requestCallback)

                end, 0.7, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 1))
                if status == 1 then
                    mBtn:setEnabled(false)
                end

                local r1key, r2key = skillCfg.cost[1], skillCfg.cost[2]
                local r1cost = skillCfg.costnum[1][crazytankMineVoApi:getSkillLevelByID(self.curSelID,self.curSelType)+1]
                local r2cost = skillCfg.costnum[2][crazytankMineVoApi:getSkillLevelByID(self.curSelID,self.curSelType)+1]
                local r1, r2 = crazytankVoApi:getPropNum(r1key), crazytankVoApi:getPropNum(r2key)

                G_addSp3(dBg, ccp(G_getW(dBg) * 0.5-60,costPosY), "crazytank_"..r1key..".png", {anchorCcp = ccp(1,0.5),scale = 0.3})
                G_addLb(dBg, ccp(G_getW(dBg) * 0.5-50,costPosY), r1cost , 18, {anchorCcp = ccp(0, 0.5), fColor = (r1 < r1cost) and G_ColorRed or G_ColorWhite })
                G_addSp3(dBg, ccp(G_getW(dBg) * 0.5+50,costPosY), "crazytank_"..r2key..".png", {anchorCcp = ccp(1,0.5),scale = 0.3})
                G_addLb(dBg, ccp(G_getW(dBg) * 0.5+60,costPosY), r2cost , 18, {anchorCcp = ccp(0, 0.5), fColor = (r2 < r2cost) and G_ColorRed or G_ColorWhite  })
            end
            
        elseif status == 3 then
            G_createBotton(dBg, ccp(G_getW(dBg) * 0.5, btnPosY), {getlocal("collect_border_save"), G_getLS(18, 16), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)
                local function requestCallback( fn, data )
                    local ret, sData = base:checkServerData(data)
                    if ret then
                        local vo = crazytankMineVoApi:getVo()
                        vo:updateSpecialData(sData.data.crazywk)
                        if sData.data.crazytank then
                            crazytankVoApi:formatData(sData.data.crazytank)
                        end

                        self:refresh()
                        self:refreshTree()
                    end
                end
                socketHelper:crazyTankMine_saveRefresh(self.curSelID,1,requestCallback)
            end, 0.7, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 1))

            G_createBotton(dBg, ccp(G_getW(dBg) * 0.5+160, btnPosY), {getlocal("cancel"), G_getLS(18, 16), G_ColorBlack}, "crazytank_newBtn9.png", "crazytank_newBtn9_Down.png", "crazytank_newBtn9.png", function (...)
                local function requestCallback( fn, data )
                    local ret, sData = base:checkServerData(data)
                    if ret then
                        local vo = crazytankMineVoApi:getVo()
                        vo:updateSpecialData(sData.data.crazywk)
                        if sData.data.crazytank then
                            crazytankVoApi:formatData(sData.data.crazytank)
                        end

                        self:refresh()
                        self:refreshTree()
                    end
                end
                socketHelper:crazyTankMine_saveRefresh(self.curSelID,2,requestCallback)
            end, 0.7, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 1))

            showRefreshBtn(-160)
        end

        if skillCfg.change then
            local pos = ccp(0, 0)
            local infoBtn = G_addMenuInfo2(dBg, self.layerNum, ccp(G_getW(dBg) - 18, btnPosY - 16.5), {}, nil, 0.7, G_getLS(22, 22), function ()

                self:showAttributeExchangeTip(self.curSelID, ccp(pos.x + 23, pos.y - 5))

            end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 6, zorder = 5})

            local x, y = G_getSpriteWorldPosAndSize(infoBtn)
            pos = ccp(x, y)
        end

        self.isWashOprate = false
    end
end

function crazytankStudySD:refreshTree()
    self.groupLockTb = {}
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function crazytankStudySD:tvHandler(cell,idx,cellH)
    if self.treeCfg[idx+1] then
        local buffCfg = crazytankMineVoApi:getStudyCfg()
        local skillCfg = crazytankMineVoApi:getCfg().region
        local posXTb = {90,205,320}
        local cellW = G_getW(self.bgLayer)
        --区域buff
        for k, v in pairs(self.treeCfg[idx+1]) do
            local unlock = crazytankMineVoApi:getSkillUnlockStateByID(v.id,"tree")
            local skillBgPic = "crazywks_buffBgc_"..v.ra..".png"
            if unlock == 0 then
                skillBgPic = "crazywks_buffBgc_1.png"
            end
            if #v.costnum <= crazytankMineVoApi:getSkillLevelByID(v.id,"tree") then
                skillBgPic = "crazywks_buffBgc_m.png"
            end

            local function selSkill()
                self.curSelType = "tree"
                self.curSelID = v.id
                self:refresh()
                self:refreshTree()
                self:setUnderStudyShow()
            end
            local skillBg = G_addSp3(cell, ccp(posXTb[v.pos[2]],cellH-(v.pos[1]-1)*100), skillBgPic, {anchorCcp = ccp(0.5,1),callFun = selSkill,layerNum = self.layerNum,touchNum = 2})
            G_addSp3(skillBg, ccp(G_getW(skillBg)/2+1,G_getH(skillBg)/2-1), "crazywks_buff_"..v.buff..".png", {anchorCcp = ccp(0.5,0.5),scale = 1})
            if self.curSelType == "tree" and self.curSelID == v.id then
                G_addSp3(skillBg, ccp(G_getW(skillBg)/2+1,G_getH(skillBg)/2-1), "crazywks_select.png", {anchorCcp = ccp(0.5,0.5),scale = 1.4})
            end
            if unlock == 0 then
               G_addSp3(skillBg, getCenterPoint(skillBg), "crazywks_buffBgc_mark.png", {anchorCcp = ccp(0.5, 0.5), noTouch = true}) 
            end

            AddProgramTimer(skillBg, ccp(G_getW(skillBg)/2,-10), 10, 11, crazytankMineVoApi:getSkillLevelByID(v.id,"tree").."/"..#v.costnum, "crazywks_proBg.png", "crazywks_pro.png", 11, nil, nil, nil, nil, 18)
            local ccprogress = skillBg:getChildByTag(10)
            ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
            ccprogress:setPercentage((crazytankMineVoApi:getSkillLevelByID(v.id,"tree")/#v.costnum)*100)

            if v.next then
                local hasline = false
                local nn = #v.next
                if nn == 3 then
                    local d0 = v.pos[2]
                    local d1 = buffCfg[v.next[1]].pos[2]
                    local d2 = buffCfg[v.next[2]].pos[2]
                    local d3 = buffCfg[v.next[3]].pos[2]
                    if (d0 - d1) == 0 and (d0 - d2) == -1 and (d0 - d3) == -2 then
                        local line = G_addSp3(skillBg, ccp(G_getW(skillBg)/2 - 2.5,2), "crazywks_line4.png", {anchorCcp = ccp(0, 1),scale = 1, flipX = true})
                        hasline = true
                    end
                end
                if not hasline then
                    for kk, vv in pairs(v.next) do
                        local nextBuffPosX = buffCfg[vv].pos[2]
                        local curPosX = v.pos[2]
                        local linePic,lineFlipX,lineAnchor
                        if nextBuffPosX < curPosX then
                            lineFlipX = false
                            lineAnchor = ccp(1,1)
                            if curPosX - nextBuffPosX == 2 then
                                linePic = "crazywks_line1.png"
                            elseif curPosX - nextBuffPosX == 1 then
                                linePic = "crazywks_line2.png"
                            end
                        elseif nextBuffPosX > curPosX then
                            lineAnchor = ccp(0,1)
                            lineFlipX = true
                            if curPosX - nextBuffPosX == -2 then
                                linePic = "crazywks_line1.png"
                            elseif curPosX - nextBuffPosX == -1 then
                                linePic = "crazywks_line2.png"
                            end
                        else
                            lineAnchor = ccp(0.5,1)
                            lineFlipX = false
                            linePic = "crazywks_line3.png"
                        end
                        if linePic ~= nil then
                            local line = G_addSp3(skillBg, ccp(G_getW(skillBg)/2+1,2), linePic, {anchorCcp = lineAnchor,scale = 1})
                            line:setFlipX(lineFlipX)
                        end
                    end
                end
            end
        end
        --区域技能
        if skillCfg[idx+1] then
            local unlock = crazytankMineVoApi:getSkillUnlockStateByID(skillCfg[idx+1].id,"skill")
            local skillBgPic = "crazywks_buffBgs_"..skillCfg[idx+1].ra..".png"
            if unlock == 0 then
                skillBgPic = "crazywks_buffBgs_1.png"
            end
            if #skillCfg[idx+1].costnum[1] <= crazytankMineVoApi:getSkillLevelByID(skillCfg[idx+1].id,"skill") then
                skillBgPic = "crazywks_buffBgs_m.png"
            end

            local function selSkill()
                self.curSelType = "skill"
                self.curSelID = skillCfg[idx+1].id
                self:refresh()
                self:refreshTree()
                self:setUnderStudyHide()
            end
            local skillBg = G_addSp3(cell, ccp(435,119), skillBgPic, {anchorCcp = ccp(0.5,1),callFun = selSkill,layerNum = self.layerNum,touchNum = 2})
            G_addSp3(skillBg, ccp(G_getW(skillBg)/2,G_getH(skillBg)/2-1), ((crazytankMineVoApi:getSkillTypeByID(skillCfg[idx+1].id) == 0) and "crazywks_buff.png" or "crazywks_anti.png"), {anchorCcp = ccp(0.5,0.5),scale = 1,noTouch=true})
            if self.curSelType == "skill" and self.curSelID == skillCfg[idx+1].id then
                G_addSp3(skillBg, ccp(G_getW(skillBg)/2+1,G_getH(skillBg)/2-1), "crazywks_select.png", {anchorCcp = ccp(0.5,0.5),scale = 1.4,noTouch=true})
            end
            if unlock == 0 then
               G_addSp3(skillBg, getCenterPoint(skillBg), "crazywks_buffBgs_mark.png", {anchorCcp = ccp(0.5, 0.5), noTouch = true}) 
            end
            AddProgramTimer(skillBg, ccp(G_getW(skillBg)/2,-10), 10, 11, crazytankMineVoApi:getSkillLevelByID(skillCfg[idx+1].id,"skill").."/"..#skillCfg[idx+1].costnum[1], "crazywks_proBg.png", "crazywks_pro.png", 11, nil, nil, nil, nil, 18)
            local ccprogress = skillBg:getChildByTag(10)
            ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
            ccprogress:setPercentage((crazytankMineVoApi:getSkillLevelByID(skillCfg[idx+1].id,"skill")/#skillCfg[idx+1].costnum[1])*100)
        end

        --分割线
        if (idx + 1) < self.treeGroupNum then
            G_addSp3(cell, ccp(cellW * 0.5, 0), "crazywks_cutline.png", {anchorCcp = ccp(0.5, 0.5), noTouch = true})
        end

        --区域未解锁，加上锁遮罩
        local groupUnlock, deblock, degroup = crazytankMineVoApi:isGroupUnlock(idx + 1) --区域技能是否解锁
        if not groupUnlock then
            local groupMarkNode = CCNode:create()
            groupMarkNode:setContentSize(CCSizeMake(524, cellH - 12))
            groupMarkNode:setAnchorPoint(ccp(0.5, 0.5))
            groupMarkNode:setPosition(ccp(cellW * 0.5, cellH * 0.5))
            cell:addChild(groupMarkNode, 5)

            local groupMarkBg = G_addScale9Sp2(groupMarkNode, getCenterPoint(groupMarkNode), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(groupMarkNode), G_getH(groupMarkNode)), {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

            end, opacity = 255 * 0.75, priority = -(self.layerNum - 1) * 20 - 3, tag = 2})

            local lockSp = G_addSp3(groupMarkNode, getCenterPoint(groupMarkNode), "crazytank_groupskill_lock1.png", {anchorCcp = ccp(0.5, 0.5), callFun = function ( ... )

                local factor = 0.8
                local shakeTargetSp = tolua.cast(groupMarkNode:getChildByTag(3), "LuaCCSprite")
                local acArr = CCArray:create()
                acArr:addObject(CCEaseSineInOut:create(CCRotateTo:create(3 / 30 * factor, -10)))
                acArr:addObject(CCEaseSineInOut:create(CCRotateTo:create(4 / 30 * factor, 10)))
                acArr:addObject(CCEaseSineInOut:create(CCRotateTo:create(3 / 30 * factor, 0)))
                acArr:addObject(CCEaseSineInOut:create(CCRotateTo:create(3 / 30 * factor, -18)))
                acArr:addObject(CCEaseSineInOut:create(CCRotateTo:create(4 / 30 * factor, 18)))
                acArr:addObject(CCEaseSineInOut:create(CCRotateTo:create(3 / 30 * factor, 0)))
                shakeTargetSp:runAction(CCSequence:create(acArr))

                local name, color = crazytankMineVoApi:getSkillNameAndColor(degroup, "skill")
                G_showTipsDialog(getlocal("crazytank_groupunlock_tip", {name, deblock}))
                
            end, priority = -(self.layerNum - 1) * 20 - 3, tag = 3})

            self.groupLockTb[idx + 1] = groupMarkNode
        else
            self.newGroupId = idx + 1
        end
    end
end

--正在研究的技能信息
function crazytankStudySD:showUnderStudyInfo()
    local studyData = crazytankMineVoApi:getVo().studyData
    local skillID = crazytankMineVoApi:getUnderStudySkillID()
    local tmId = string.format("t%d", skillID)
    self.cdTime = 0
    if studyData.tm and studyData.tm[tmId] and base.serverTime < studyData.tm[tmId] then
        self.cdTime = studyData.tm[tmId]
    end

    local panelSize = CCSizeMake(self.bgSize.width - 14, self.skillInfoH)
    self.underStudyPanel = CCNode:create()
    self.underStudyPanel:setContentSize(panelSize)
    self.underStudyPanel:setAnchorPoint(ccp(0.5, 0))
    self.underStudyPanel:setPosition(ccp(self.bgSize.width * 0.5, 15))
    self.bgLayer:addChild(self.underStudyPanel, 8)

    G_addScale9Sp2(self.underStudyPanel, getCenterPoint(self.underStudyPanel), "BlackBg.png", CCRect(2, 2, 2, 2), panelSize, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)


    end, opacity = 255 * 0.65, priority = -(self.layerNum) * 20 - 2})

    local skillLv = crazytankMineVoApi:getSkillLevelByID(skillID, "tree")
    local name, color = crazytankMineVoApi:getSkillNameAndColor(skillID, "tree")
    local colorTb = {G_ColorWhite, color}
    local skillNameLb, lbHeight = G_addRichLabel(self.underStudyPanel, ccp(panelSize.width * 0.5, panelSize.height - 65), getlocal("crazytank_skill_understudy", {name}), {anchorCcp = ccp(0.5, 1), color = colorTb, fw = panelSize.width - 120, ft = G_getLS(24, 22), kAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})

    local studyCostTime = crazytankMineVoApi:getSkillStudyCostTime(skillID, skillLv)
    local clockSp = G_addSp3(self.underStudyPanel, ccp(0, 0), "crazywks_clock.png", {anchorCcp = ccp(0,0.5),scale = 1.0,noTouch=true})
    local studyTimeLb = G_addLb(self.underStudyPanel, ccp(0, 0), GetTimeStrForFleetSlot(self.cdTime - base.serverTime), G_getLS(22, 18), {anchorCcp = ccp(0, 0.5), fColor = G_ColorWhite })
    local width = G_getW(clockSp, true) + G_getW(studyTimeLb)
    G_setP(clockSp, ccp(panelSize.width * 0.5 - width * 0.5, G_getPy(skillNameLb) - lbHeight - 25))
    G_setP(studyTimeLb, ccp(G_getPx(clockSp) + G_getW(clockSp, true), G_getPy(clockSp)))

    self.clockSp = clockSp
    self.studyTimeLb = studyTimeLb

    --加速道具
    local speedupPropId = "p6"
    local speedupPropViewBg = G_addScale9Sp2(self.underStudyPanel, ccp(15, panelSize.height - 26), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(155, 28), {anchorCcp = Anchor.MiddleLeft, callFun = function (...)

        crazytankVoApi:openShopDialog(self.layerNum + 1)

    end, priority = -(self.layerNum) * 20 - 4})

    local speedupPropAddBtn = G_createBotton(speedupPropViewBg, ccp(G_getW(speedupPropViewBg) - 17, G_getH(speedupPropViewBg) * 0.5), {}, "crazytank_addbtn.png", "crazytank_addbtn_down.png", "crazytank_addbtn.png", function (...)

        crazytankVoApi:openShopDialog(self.layerNum + 1)

    end, 0.82, -(self.layerNum) * 20 - 5, 3, nil, ccp(0.5, 0.5))
    
    local propSp = G_addSp3(speedupPropViewBg, ccp(25, G_getH(speedupPropViewBg) * 0.5), crazytankVoApi:getPropPic(speedupPropId), {anchorCcp = Anchor.MiddleCenter, scale = 0.45, noTouch = true})

    self.speedupPropOwnNum = crazytankVoApi:getPropNum(speedupPropId)
    self.speedupPropNumLb = G_addLb(speedupPropViewBg, ccp(82, G_getH(speedupPropViewBg) * 0.5), FormatNumber(self.speedupPropOwnNum), 20, {anchorCcp = Anchor.MiddleCenter})


    local numPosY = 165
    local editBoxBg, editBox

    local crazytankCfg = crazytankVoApi:getCfg()

    local leftTime = self.cdTime - base.serverTime
    local needNum = math.ceil(leftTime / crazytankCfg.timeup[2])

    self.speedupPropMaxNum = math.min(needNum, self.speedupPropOwnNum)
    self.speedupPropNum = self.speedupPropMaxNum

    self.speedupPropCostNumLb = G_addLb(self.underStudyPanel, ccp(panelSize.width * 0.5, numPosY), self.speedupPropMaxNum, 22, {anchorCcp = Anchor.MiddleCenter, zorder = 3})

    self.speedupTimeLb = G_addLb(self.underStudyPanel, ccp(panelSize.width * 0.5, numPosY - 18), getlocal("crazytank_speeduptime", {GetTimeStrForFleetSlot(0)}), G_getLS(22, 18), {anchorCcp = Anchor.UpperCenter, zorder = 3, fColor = G_ColorGreen})

    local function refresh()
        self.speedupPropCostNumLb:setString(string.format("%d/%d", self.speedupPropNum, self.speedupPropMaxNum))
        self.speedupTimeLb:setString(getlocal("crazytank_speeduptime", {GetTimeStrForFleetSlot(self.speedupPropNum * crazytankCfg.timeup[2])}))
    end

    editBoxBg = G_addScale9Sp2(self.underStudyPanel, ccp(panelSize.width * 0.5, numPosY), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(120, 33), {anchorCcp = ccp(0.5, 0.5), callFun = function (...)

        if editBox then
            editBox:setVisible(true)
        end

    end, priority = -(self.layerNum) * 20 - 4})

    local xbox = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_kuang5.png", CCRect(4, 4, 2, 2), function () end)
    editBox = G_editBoxWithNumberShow(self.underStudyPanel, 1, ccp(G_getPx(editBoxBg), G_getPy(editBoxBg)), xbox, CCSizeMake(120, 33), 0, 100000, 0, self.speedupPropCostNumLb, function (inputstr)

        self.speedupPropNum = tonumber(inputstr)
        self:refreshUnderStudyInfo()

    end)
    editBox:setAnchorPoint(ccp(0.5, 0.5))

    local minusBtn = G_createBotton(self.underStudyPanel, ccp(G_getPx(editBoxBg) - 90, G_getPy(editBoxBg)), {}, "crazytank_subbtn.png", "crazytank_subbtn_down.png", "crazytank_subbtn.png", function (...)

        self.speedupPropNum = math.max(self.speedupPropNum - 1, 0)
        self:refreshUnderStudyInfo()

    end, 0.82, -(self.layerNum) * 20 - 4, 3, nil, ccp(0.5, 0.5))
    G_addScale9Sp2(self.underStudyPanel, ccp(G_getPx(minusBtn), G_getPy(minusBtn)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(50,50), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum)*20-9, callFun = function (...)

        self.num = math.max(self.speedupPropNum - 1, 0)
        self:refreshUnderStudyInfo()

    end})

    local addBtn = G_createBotton(self.underStudyPanel, ccp(G_getPx(editBoxBg) + 90, G_getPy(editBoxBg)), {}, "crazytank_addbtn.png", "crazytank_addbtn_down.png", "crazytank_addbtn.png", function (...)

        self.speedupPropNum = math.min(self.speedupPropMaxNum, self.speedupPropNum + 1)
        self:refreshUnderStudyInfo()

    end, 0.82, -(self.layerNum) * 20 - 4, 3, nil, ccp(0.5, 0.5))
    G_addScale9Sp2(self.underStudyPanel, ccp(G_getPx(addBtn), G_getPy(addBtn)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(50,50), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum)*20-9, callFun = function (...)

        self.speedupPropNum = math.min(self.speedupPropMaxNum, self.speedupPropNum + 1)
        self:refreshUnderStudyInfo()

    end})

    self.studySpeedupBtn, self.studySpeedupMenu = G_createBotton(self.underStudyPanel, ccp(panelSize.width * 0.5, 60), {getlocal("accelerateBuild"), G_getLS(20, 18), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2_Down.png", "crazytank_newBtn2.png", function (...)
        
        local ownNum = crazytankVoApi:getPropNum(speedupPropId)
        if self.speedupPropNum == 0 then
            do return end
        end
        if self.speedupPropNum > 0 and ownNum < self.speedupPropNum then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal(string.format("commonPropName_crazytank_%s", speedupPropId))}))
            do return end
        end

        local function requestCallback( fn, data )
            local ret, sData = base:checkServerData(data)
            if ret then
                local vo = crazytankMineVoApi:getVo()
                vo:updateSpecialData(sData.data.crazywk)
                crazytankVoApi:formatData(sData.data.crazytank)

                self:refresh()
                self:refreshTree()

                self.cdTime = 0
                local studyData = crazytankMineVoApi:getVo().studyData
                if studyData.tm and studyData.tm[tmId] and base.serverTime < studyData.tm[tmId] then
                    self.cdTime = studyData.tm[tmId]
                    if self.cdTime > base.serverTime then
                        self:refreshUnderStudyInfo()
                    else
                        self:removeUnderStudyInfo()
                    end
                else
                    self:removeUnderStudyInfo()
                end

                crazytankMineVoApi:getUnderStudySkillID()
                if (self.cdTime > 0 and base.serverTime >= self.cdTime) or (self.cdTime == 0) then
                    crazytankMineVoApi:showSkillStudyFinishedLayer(skillID, self.layerNum + 2)
                    crazytankMineVoApi:saveUnderStudySkill(0, 0)
                end
            end
        end
        socketHelper:crazyTankMine_speedUpTree(skillID, self.speedupPropNum, requestCallback)
        
    end, 0.8, -(self.layerNum) * 20 - 6, nil, nil, ccp(0.5, 0.5))

    self:refreshUnderStudyInfo()
end

function crazytankStudySD:removeUnderStudyInfo()
    if self.underStudyPanel and tolua.cast(self.underStudyPanel, "CCNode") then
        self.underStudyPanel:removeFromParentAndCleanup(true)
        self.underStudyPanel = nil
        self.clockSp = nil
        self.studyTimeLb = nil
        self.studySpeedupBtn, self.studySpeedupMenu =  nil, nil
        self.speedupPropCostNumLb = nil
    end
end

function crazytankStudySD:refreshUnderStudyInfo()
    if not self.underStudyPanel or not tolua.cast(self.underStudyPanel, "CCNode") then
        do return end
    end

    local crazytankCfg = crazytankVoApi:getCfg()

    self.speedupPropOwnNum = crazytankVoApi:getPropNum("p6")
    
    local leftTime = self.cdTime - base.serverTime
    local needNum = math.ceil(leftTime / crazytankCfg.timeup[2])
    if needNum < self.speedupPropNum then
        self.speedupPropNum = needNum
        self.speedupPropMaxNum = needNum
    end
    self.speedupPropCostNumLb:setString(string.format("%d/%d", self.speedupPropNum, self.speedupPropMaxNum))
    self.speedupTimeLb:setString(getlocal("crazytank_speeduptime", {GetTimeStrForFleetSlot(self.speedupPropNum * crazytankCfg.timeup[2])}))
    self.speedupPropNumLb:setString(FormatNumber(self.speedupPropOwnNum))

    if self.speedupPropOwnNum > 0 then
        self.studySpeedupBtn:setEnabled(true)
    else
        self.studySpeedupBtn:setEnabled(false)
    end

    self.studyTimeLb:setString(GetTimeStrForFleetSlot(self.cdTime - base.serverTime))
end

function crazytankStudySD:setUnderStudyShow()
    if self.underStudyPanel and tolua.cast(self.underStudyPanel, "CCNode") then
        self.underStudyPanel:setVisible(true)
        self.underStudyPanel:setPositionX(self.bgSize.width * 0.5)
    end
end

function crazytankStudySD:setUnderStudyHide()
    if self.underStudyPanel and tolua.cast(self.underStudyPanel, "CCNode") then
        self.underStudyPanel:setVisible(false)
        self.underStudyPanel:setPositionX(99999)
    end 
end

--检测是否有新区域解锁
function crazytankStudySD:checkHasGroupUnlock()
    local region = crazytankMineVoApi:getCfg().region
    if self.newGroupId == #region then
        return false
    end

    local groupUnlock, deblock, degroup = crazytankMineVoApi:isGroupUnlock(self.newGroupId + 1) --区域是否解锁
    if groupUnlock then
        return true
    end

    return false
end

--区域解锁特效
function crazytankStudySD:showGroupUnlockEffect(callback)
    local groupMarkNode = self.groupLockTb[self.newGroupId + 1]
    if not groupMarkNode or tolua.isnull(groupMarkNode) then
        if callback then
            callback()
        end
        do return end
    end

    local offsetHeight, totalHeight = 0, 0
    for i = 1, self.treeGroupNum do
        totalHeight = totalHeight + self.cellHeightTb[i]
        if i <= (self.newGroupId + 1) then
            offsetHeight = offsetHeight + self.cellHeightTb[i]
        end
    end

    local addHeight = (self.tvHeight - self.cellHeightTb[self.newGroupId + 1]) * 0.5

    local recordPoint = self.tv:getRecordPoint()
    self.tv:recoverToRecordPoint(ccp(recordPoint.x, offsetHeight - totalHeight + addHeight))

    groupMarkNode = tolua.cast(self.groupLockTb[self.newGroupId + 1], "CCNode")
    local markBg = tolua.cast(groupMarkNode:getChildByTag(2), "LuaCCScale9Sprite")
    local lockSp = tolua.cast(groupMarkNode:getChildByTag(3), "CCSprite")
    local lockeffSp = G_addSp3(lockSp, getCenterPoint(lockSp), "crazytank_groupskill_lockeff1.png", {anchorCcp = ccp(0.5, 0.5), noTouch = true})
    G_setBlendFunc(lockeffSp, GL_SRC_ALPHA, GL_ONE)
    G_playFrame(lockSp, {frmn = 13, perdelay = 0.1, frname = "crazytank_groupskill_lock", callback = function ()
        groupMarkNode:removeFromParentAndCleanup(true)
        groupMarkNode = nil
        if callback then
            callback()
        end
    end})
    G_playFrame(lockeffSp, {frmn = 13, perdelay = 0.1, frname = "crazytank_groupskill_lockeff", callback = function () end})
end

function crazytankStudySD:tvRecordPoint(skillID)
    local offsetHeight, totalHeight = 0, 0
    for i = 1, self.treeGroupNum do
        totalHeight = totalHeight + self.cellHeightTb[i]
        if i <= self.newGroupId then
            offsetHeight = offsetHeight + self.cellHeightTb[i]
        end
    end

    if skillID then
        local pos = crazytankMineVoApi:getCfg().tree[skillID].pos[1]
        local height = pos * 100 + 50
        local pointY = height - totalHeight

        local recordPoint = self.tv:getRecordPoint()
        recordPoint.y = height - totalHeight
        if recordPoint.y > 0 then
            recordPoint.y = 0
        elseif recordPoint.y < -totalHeight then
            recordPoint.y = -totalHeight
        end
        self.tv:recoverToRecordPoint(recordPoint)
    else
        local addHeight = (self.tvHeight - self.cellHeightTb[self.newGroupId]) * 0.5

        local recordPoint = self.tv:getRecordPoint()
        self.tv:recoverToRecordPoint(ccp(recordPoint.x, offsetHeight - totalHeight + addHeight))
    end
end

function crazytankStudySD:showAttributeExchangeTip(skillID, pos)
    layerNum = self.layerNum + 1
    self.tipLayer = CCLayer:create()
    G_setP(self.tipLayer, ccp(0, 0))
    self.tipLayer:setTouchEnabled(true)
    
    local function touchEvent(fn, x, y, touch)
        if fn == "began" then
            return true
        elseif fn == "moved" then
        elseif fn == "ended" then
            self:closeAttributeExchangeTip()
        else
        end
    end
    self.tipLayer:setBSwallowsTouches(false)
    self.tipLayer:registerScriptTouchHandler(touchEvent, false, -(layerNum - 1) * 20 - 6, false)
    sceneGame:addChild(self.tipLayer, layerNum)


    local tipBg = G_addScale9Sp2(self.tipLayer, ccp(0, 0), "crazywk_tipkuang.png", CCRect(12, 30, 2, 2), CCSizeMake(300, 95), {anchorCcp = ccp(1, 1), priority = -(layerNum - 1) * 20 - 7})
    tipBg:setPosition(pos)

    local skillCfg = crazytankMineVoApi:getCfg().region[skillID]
    local color = {G_ColorWhite, G_ColorGreen, G_ColorWhite}
    local tipLb, height = G_addRichLabel(tipBg, ccp(10, G_getH(tipBg) - 28), getlocal("crazywk_attri_exchange_rule1", {skillCfg.change * 100}), {anchorCcp = ccp(0, 1), color = color, fw = G_getW(tipBg) - 20, ft = G_getLS(16, 16), kAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop})
end

function crazytankStudySD:closeAttributeExchangeTip()
    if self.tipLayer and tolua.cast(self.tipLayer, "CCLayer") then
        self.tipLayer:removeFromParentAndCleanup(true)
        self.tipLayer = nil
    end
end

function crazytankStudySD:formatCfg(cell,idx,cellH)
    local temp1 = crazytankMineVoApi:getStudyCfg()
    local temp2 = G_clone(crazytankMineVoApi:getCfg().region)
    self.treeCfg = {}
    for k, v in pairs(temp1) do
        if self.treeCfg[v.group] == nil then
            self.treeCfg[v.group] = {}
        end
        table.insert(self.treeCfg[v.group],v)
    end
    for k, v in pairs(self.treeCfg) do
        local minColumnNum = 999
        for kk, vv in pairs(v) do
            if vv.pos[1] < minColumnNum then
                minColumnNum = vv.pos[1]
            end
        end
        for kk, vv in pairs(v) do
            vv.pos[1] = vv.pos[1] + 1 - minColumnNum
        end
    end
end

function crazytankStudySD:tick()
    if self.underStudyPanel and tolua.cast(self.underStudyPanel, "CCNode") then
        if self.cdTime > base.serverTime then
            self:refreshUnderStudyInfo()
        else
            if self.cdTime > 0 and self.cdTime <= base.serverTime then
                local function requestCallback()
                    crazytankMineVoApi:checkSkillStudyFinishedShow(self.layerNum + 2)
                    self:refresh()
                    self:refreshTree()
                    self:removeUnderStudyInfo()
                end
                crazytankMineVoApi:get(requestCallback)

                self.cdTime = 0
            end
        end
    end
end

function crazytankStudySD:disposeOther() 
    crazytankVoApi:removeShowedDialog(self)
    crazytankMineVoApi:setStudyDialogIsShow(false)
    base:removeFromNeedRefresh(self)
    
    if self.dataTb.useCallFunc then
        self.dataTb.useCallFunc()
    end

    eventDispatcher:removeEventListener("crazywks.refresh", self.refreshListener)
    self.refreshListener = nil

    self:removeUnderStudyInfo()
end