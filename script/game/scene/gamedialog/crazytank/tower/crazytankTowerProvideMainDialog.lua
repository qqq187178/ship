--[[
	塔 养成
]]

local crazytankTowerProvideMainDialog = class("crazytankTowerProvideMainDialog", smallDialog:new())

function crazytankTowerProvideMainDialog:dispose()
	crazytankVoApi:removeShowedDialog(self)
	G_rp("public/crazytank/crazytank_provide", 1)
    G_rp("public/crazytank/crazytank_mount", 1)
    G_rp("public/crazytank/crazytank_tower", 1)

    eventDispatcher:removeEventListener("crazytank.tower.provide.refresh", self.refreshListener)
    self.refreshListener = nil

	self = nil
end

function crazytankTowerProvideMainDialog:ctor(layerNum)
	crazytankVoApi:addShowedDialog(self)
	G_ap("public/crazytank/crazytank_provide", 1, true)
    G_ap("public/crazytank/crazytank_mount", 1, true)
    G_ap("public/crazytank/crazytank_tower", 1, true)

    self.currentIdx = 1 --当前选中
    self.sysList = crazytankVoApi:getTowerProvideSys()

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 

    local size = CCSizeMake(546, 840 )
    local titleStr = getlocal("crazytank_provide_title")

    local dialogBg, titleLb, closeBtn, closeMenu = G_CreateCrazytank_SmallDialog1(size, {titleStr }, handler(self, self.close), self.layerNum,{addBlackBg = true} )

    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(size.width,size.height)

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0, layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 0),callFun=handler(self, self.close)})

    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1),
                        CCSizeMake(G_SW, (G_SH-G_getH(self.bgLayer)-5)/2), { opacity = 0,layerNum = self.layerNum, touchNum = 9, anchorCcp = ccp(0.5, 1),callFun=handler(self, self.close)})

    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    --提示
    local strTb, formatTb = {}, {}
	for k = 1, 4 do
		local str = getlocal("crazytank_provide_i_" .. k)

        table.insert(strTb, str)
        local format = {}
        table.insert(formatTb, format)
    end

    --提示
    local function showRuleInfo( )
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, 
            getlocal("dialog_title_prompt"),
             strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})
    end


    G_createBotton(self.bgLayer,ccp( G_getW(self.bgLayer) - 30 , G_getH(self.bgLayer) - 90 ),nil,"menuinfoicon.png","menuinfoicon.png","menuinfoicon.png",showRuleInfo, 
        1, -(self.layerNum - 1) * 20 - 10, 20, nil, ccp(1, 1))

    --背景
	G_addSp_noPlist(self.bgLayer, "public/crazytank/crazytank_provide_bigbg.png", 
				ccp( G_getW(self.bgLayer) * 0.5, G_getH(self.bgLayer) - 73), {anchorCcp = ccp(0.5, 1)})

	local tvSize = CCSizeMake(G_getW(self.bgLayer), G_getH(self.bgLayer) - 80)
    self.tv = G_createTableView(tvSize, 1, tvSize,  handler(self, self.tableCellAtIndex) )
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(0, 0)
    self.tv:setMaxDisToBottomOrTop(0)
    self.bgLayer:addChild(self.tv, 2)


    self.refreshListener = function (event, data)
        self:refreshPage()
    end
    eventDispatcher:addEventListener("crazytank.tower.provide.refresh", self.refreshListener) 

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 194 then
        crazyTankGuideMgr:setGuideStepField(195, self.upbtn)
        crazyTankGuideMgr:toNextStep()
    end    
end

function crazytankTowerProvideMainDialog:tableCellAtIndex( cell, cellSize, idx, cellNum )

    local current = self.sysList[self.currentIdx]

	--道具图标
	local iconPic = "crazytank_provide_big_" .. current.key .. ".png"
	local iconSp = G_addSp3(cell, ccp(cellSize.width*0.5, cellSize.height - 160 ), iconPic, {anchorCcp = ccp(0.5, 0.5)})
        
	--道具名称
	local iconName = getlocal("crazytank_provide_sys_" .. current.key)
	G_addWrapLb2(cell, ccp(G_getPx(iconSp), G_getPy(iconSp) + G_getH(iconSp) * 0.5 + 10 ),iconName, G_getLS(22, 19), cellSize.width, {lbType = "center", anchorCcp = ccp(0.5, 0), bold = true})
    

    local function formatAttributeValue(ek, ev)
        if ek == "spd" then
            return ev
        else
            if ev == 0 then
                return "0%"
            end
            return string.format("%.2f%%", ev * 100)
        end
    end

	--作战属性
    local yellowSp = G_addScale9Sp2(cell, ccp(cellSize.width*0.5, cellSize.height*0.5 + 65 ) , "crazytank_provide_yellowbg.png", CCRect(19, 19, 1, 1),
    		 			CCSizeMake(cellSize.width - 40, 45), {anchorCcp = ccp(0.5, 1) })
    local changeSp = G_addSp3(yellowSp, ccp( 10, G_getH(yellowSp) * 0.5) ,"crazytank_provide_btn_ref.png", { clickWait = true, layerNum = self.layerNum, anchorCcp = ccp(0, 0.5), callFun = function()
        crazytankVoApi:openTowerProvideAttChangeDialog(self.layerNum + 1)
    end})
    self.changeSp = changeSp
    local fightTb = crazytankVoApi:getTowerProvideCurrentFightAtt()
    if fightTb and next(fightTb) then
        local fightStr = getlocal("crazytank_provide_sys_fight")
        local lb1 = G_addLb(yellowSp, ccp(55, G_getH(yellowSp) * 0.5 ), fightStr, G_getLS(21, 17), { fColor = ccc3(170, 170, 170),  anchorCcp = ccp(0, 0.5)})
         
        local attStr = getlocal("crazytank_tower_spoils_name_" .. fightTb.attrKey ) .. " +" .. formatAttributeValue(fightTb.attrKey, fightTb.value)
        G_addLb(yellowSp, ccp(G_getPx(lb1) + G_getW(lb1), G_getH(yellowSp) * 0.5 ), attStr, G_getLS(21, 17), {  anchorCcp = ccp(0, 0.5)})
         
        --升一级加的属性
        local addVa = formatAttributeValue(fightTb.attrKey, crazytankVoApi:getTowerCfg().sysfightvalue) 
        local addStr = "(+" .. addVa .. ")"
        G_addLb(yellowSp, ccp( G_getW(yellowSp) - 60 , G_getH(yellowSp) * 0.5 ), addStr, G_getLS(21, 17), { fColor = G_ColorGreen,  anchorCcp = ccp(0.5, 0.5)})
    end

    --系统属性
    local graySp = G_addScale9Sp2(cell, ccp(cellSize.width*0.5, G_getPy(yellowSp) - G_getH(yellowSp) - 8  ) , "crazytank_provide_graybg.png", CCRect(19, 19, 1, 1),
    		 			CCSizeMake(G_getW(yellowSp), G_getH(yellowSp)), {anchorCcp = ccp(0.5, 1) })
    local sysAttStr = getlocal("crazytank_provide_sys_att")
    local lb1 = G_addLb(graySp, ccp(55, G_getH(graySp) * 0.5 ), sysAttStr, G_getLS(21, 17), { fColor = ccc3(170, 170, 170),  anchorCcp = ccp(0, 0.5)})
     
    local attStr = getlocal("crazytank_tower_spoils_name_" .. current.key ) .. " +" .. formatAttributeValue(current.key, current.value)
    G_addLb(graySp, ccp(G_getPx(lb1) + G_getW(lb1), G_getH(graySp) * 0.5 ), attStr, G_getLS(21, 17), {  anchorCcp = ccp(0, 0.5)})
  

    --升一级加的属性
    local addVa = formatAttributeValue(current.key, current.extranum) 
    local addStr = "(+" .. addVa .. ")"
    G_addLb(graySp, ccp( G_getW(graySp) - 60 , G_getH(graySp) * 0.5 ), addStr, G_getLS(21, 17), { fColor = G_ColorGreen,  anchorCcp = ccp(0.5, 0.5)})

    local btnPy = G_getPy(graySp) - G_getH(graySp) - 10
	local isize = 120
    local itemSpace = 5
    local rowNum = 4
    local firstPosX = G_getCenterSx(cellSize.width, isize, rowNum, itemSpace)	

    for index, info in ipairs(self.sysList) do
    	local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2

    	local btnPic = "crazytank_provide_tab_" .. info.key .. ".png"
    	local tabSp = G_addSp3(cell, ccp(px, btnPy) ,btnPic, { clickWait = true, layerNum = self.layerNum, anchorCcp = ccp(0.5, 1), callFun = function()
            if not info.isOpen then
                local tipStr = getlocal("crazytank_provide_unlock_tip", {info.unlcok})
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)
                return 
            end

            if self.currentIdx == index then return end 
            self.currentIdx = index
            self:refreshPage()
        end})

        --等级
        local lvBg = G_addScale9Sp2(tabSp, ccp( 3, 1), "crazytank_bpduanbg.png", CCRect(14, 7, 1, 1),
                    CCSizeMake(60, 30), { opacity = 80, anchorCcp = ccp(0, 0)})
        G_addLb(lvBg, ccp(5, G_getH(lvBg) * 0.5 ), getlocal("fightLevel", {info.lv}), G_getLS(21, 17), {  anchorCcp = ccp(0, 0.5)})
        
        if self.currentIdx == index then --选中框
            G_addScale9Sp2(tabSp, ccp( G_getW(tabSp) * 0.5, G_getH(tabSp) * 0.5), "crazytank_tankselectbg.png", CCRect(28, 28, 1, 1),
                    CCSizeMake(G_getW(tabSp) + 5, G_getH(tabSp) + 5), {  anchorCcp = ccp(0.5, 0.5)})

        end

        if not info.isOpen then
            G_addSp3(tabSp, ccp( G_getW(tabSp) * 0.5 , G_getH(tabSp) * 0.5) ,"crazytank_mount_lock.png", {anchorCcp = ccp(0.5, 0.5)})
        end
    end

    --升级道具
    local upBgPic = "crazytank_eq1.png"
    local progressIconBg = G_addSp3(cell, ccp(50, cellSize.height - 570 ), upBgPic, {anchorCcp = ccp(0, 0.5)})
    local upPic = "crazytank_" .. current.costKey .. ".png"
    local upSp = G_addSp3(progressIconBg, getCenterPoint(progressIconBg), upPic, {anchorCcp = ccp(0.5, 0.5)})
    upSp:setScale( G_getW(progressIconBg) / G_getW(upSp) )

    local haveNum = crazytankVoApi:getPropNum(current.costKey)

    local progressStr = haveNum .. "/" .. current.upNeed
    local percent = nil
    if haveNum > current.upNeed then
        percent = 100
    else
        percent = math.floor(haveNum / current.upNeed * 100)
    end

    AddProgramTimer(cell, ccp(cellSize.width * 0.5 + 30 , G_getPy(progressIconBg) -20 ), 24, 25, progressStr, "crazytank_provide_progressbg.png", "crazytank_provide_progress.png", 26, nil, 1.05, nil, nil, 20)
    local progress = cell:getChildByTag(24)
    progress = tolua.cast(progress, "CCProgressTimer")
    progress:setPercentage(percent)

    --道具名字
    local iconName = getlocal("crazytank_name_" .. current.costKey)
    G_addWrapLb2(cell, ccp( G_getPx(progressIconBg) + 100 ,  G_getPy(progressIconBg) + 20 ),iconName, G_getLS(22, 19), cellSize.width, {lbType = "left", anchorCcp = ccp(0, 0.5), bold = true})

    --打开商店
    local function onClickAdd( )
        crazytankVoApi:openShopDialog(self.layerNum + 1, nil, 13)
    end

    G_createBotton(cell,ccp( G_getPx(progressIconBg) + 415 , G_getPy(progressIconBg) - 18 ),nil,"crazytank_addbtn.png","crazytank_addbtn_down.png","crazytank_addbtn.png",onClickAdd, 
        0.65, -(self.layerNum - 1) * 20 - 10, 20, nil, ccp(0, 0.5))



    local function onClick()
        crazytankVoApi:sockRequest("tower.upgrade", { id = self.currentIdx, num = 1 }, function(data)
            local tipStr = getlocal("alien_tech_upgrade_success")
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tipStr, 28)
            
            eventDispatcher:dispatchEvent("crazytank.dialog.refresh",  {action = "tank.refresh"})
            eventDispatcher:dispatchEvent("crazytank.dialog.refresh",  {action = "otherfunc.refresh"})
            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
            self:refreshPage()

            if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 195 then
                crazyTankGuideMgr:setGuideStepField(197, self.changeSp)
                crazyTankGuideMgr:toNextStep()
            end
        end) 
    end
    local upbtn = G_createBotton(cell, ccp(cellSize.width * 0.5 , G_getPy(progressIconBg) - 110 ), nil, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", onClick, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))     
    G_addLb(upbtn, ccp(G_getW(upbtn) * 0.5, 15 ), getlocal("upgradeBuild"), G_getLS(19,19),  {fColor = ccc3(0,0,0), anchorCcp = ccp(0.5, 0.5)})
    local paySp = G_addSp3(upbtn, ccp( G_getW(upbtn) * 0.5 - 5, G_getH(upbtn) - 12 ), upPic, {anchorCcp = ccp(1, 0.5), scale = 0.35})
    --数量
    G_addLb(upbtn, ccp( G_getPx(paySp) + 5 , G_getH(upbtn) - 12 ), current.upNeed, G_getLS(18,18),  {bold = true, anchorCcp = ccp(0, 0.5)})


    if current.isMaxLv then --满级
        upbtn:setEnabled(false)
    else
        if haveNum >= current.upNeed then --道具够
            upbtn:setEnabled(true)
        else --道具不够
            upbtn:setEnabled(false)
        end 
    end
    self.upbtn = upbtn
end

function crazytankTowerProvideMainDialog:refreshPage()
    self.sysList = crazytankVoApi:getTowerProvideSys()

    if self.tv then
        self.tv:reloadData()
    end
end

return crazytankTowerProvideMainDialog