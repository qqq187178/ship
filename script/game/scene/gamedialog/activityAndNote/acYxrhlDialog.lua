acYxrhlDialog = commonDialog:new()

function acYxrhlDialog:new(refreshCallFunc)
    local nc={
        
    }
    setmetatable(nc, self)

    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil

    G_ap("public/acYxrhl/acYhrhl")
    return nc
end

function acYxrhlDialog:dispose()
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    
    self = nil
    G_rp("public/acYxrhl/acYhrhl")
    G_rj("public/acYxrhl/acYhrhl_bkg.jpg")
end

function acYxrhlDialog:initTableView()
    self.panelLineBg:setVisible(false)

    self:initTitle()
end

function acYxrhlDialog:updateUI()
    if self and self.tv then
        local recordPoint = self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    
end

function acYxrhlDialog:initTitle()
    local vo = acYxrhlVoApi:getAcVo()
    local acCfg = acYxrhlVoApi:getCfg()
    local bkgSp = G_addSp_noPlist(self.bgLayer, "public/acYxrhl/acYhrhl_bkg.jpg", ccp(0,G_SH-300), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})
    G_addSp(self.bgLayer, ccp(G_SW/2,0), "acYhrhl_bkg2.png", {anchorCcp=ccp(0.5,0), childNum=0})
    G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "acYhrhl_banner.png", {anchorCcp=ccp(0.5,1), childNum=0})

    local st, et = vo.st, vo.et
    local str = getlocal("activity_timeLabel") .. '\n' .. activityVoApi:getActivityTimeStr(st, et)
    G_addLb(self.bgLayer, ccp(G_SW*0.5, G_SH - 85), str, G_getLS(22,18), {anchorCcp=ccp(0.5,1), childNum=5, lbType="center"})

    local paramTb = {}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-105), 2, "ac_yxrhl_info", {touchNum=6,anchorCcp=ccp(1,0.5), paramTb=paramTb, childNum=5})
    G_addOneEff(self.bgLayer, ccp(81,G_SH-200), 10, "acYxrhl_effa", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,G_SH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv2(self.bgLayer, ccp(0,0), nil, CCSizeMake(G_SW, G_SH), callFun, callFun2, G_SH, 1, {touchNum = 3})
end

function acYxrhlDialog:tvHandler(cell,idx,cellH)
    local vo = acYxrhlVoApi:getAcVo()
    local cfg = acYxrhlVoApi:getCfg()

    local descLb = G_addWrapLb(cell, ccp(G_SW*0.5, G_SH-155), getlocal("ac_yxrhl_desc"), G_getLS(18, 16), 360, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=G_ColorBlue})

    local drawNum = 0
    local taskStr = ""
    local sy = G_getPy(descLb)-28
    for k,v in pairs(cfg.task) do
        local paramTb = {}
        local taskInfo = vo.task and vo.task["i"..v.index] or {0,0}
        local curValue = taskInfo[1]
        drawNum = drawNum + math.floor(curValue/v.para1) - taskInfo[2]
        parmTb = {FormatNumber(curValue-v.para1*taskInfo[2]), FormatNumber(v.para1), getlocal("alien_tech_res_name_"..RemoveFirstChar(v.para2))}
        -- local taskLb = G_addWrapLb(cell, ccp(G_SW*0.5, sy), getlocal("ac_yxrhl_task", parmTb), G_getLS(18, 16), 360, {anchorCcp=ccp(0.5,0.5), lbType="center"})
        taskStr = taskStr .. getlocal("ac_yxrhl_task", parmTb).. "\n"

        -- sy = sy - G_getH(taskLb)
    end

    G_addLabelView(cell, self.layerNum+1, ccp(G_SW*0.5-150, G_getPy(descLb)-120), CCSizeMake(336, 100), taskStr, {fontsize=G_getLS(20,18), anchorCcp=ccp(0.5, 1), touchNum=2})
    

    local function drawFun()
       local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acYxrhlVoApi:updateData(sData.data.yxrhl)
                FormatItem2(sData.data.yxrhl.reward, true, true)
                self:updateUI()
            end
        end
        socketHelper:yxrhl_receive(callback)
    end
    local drawBtn=G_addBtn(cell, self.layerNum, ccp(G_SW-80, G_SH-222), drawNum>0 and getlocal("ac_allianceshare_lab4",{drawNum}) or getlocal("daily_scene_get"), "newUI_btn4.png", "newUI_btn4.png", drawFun, {anchorCcp=ccp(0.5, 0.5), scale=0.8})
    drawBtn:setEnabled(drawNum>0)

    local function gotoFun()
       G_goToDialog("rc",self.layerNum+1,true)
    end
    local gotoBtn = G_addBtn(cell, self.layerNum, ccp(G_SW-80, G_SH-222), getlocal("activity_heartOfIron_goto"), "newUI_btn5.png", "newUI_btn5.png", gotoFun, {anchorCcp=ccp(0.5, 0.5), scale=0.8})

    if drawNum>0 then
        drawBtn:setVisible(true)
        drawBtn:setEnabled(true)
        gotoBtn:setVisible(false)
        gotoBtn:setEnabled(false)
    else
        drawBtn:setVisible(false)
        drawBtn:setEnabled(false)
        gotoBtn:setVisible(true)
        gotoBtn:setEnabled(true)
    end

    local function rhFun()
        local function sdCallfun()
            self:updateUI()
        end

        require "luascript/script/game/scene/gamedialog/activityAndNote/acYxrhlSelectSD"
        local td=acYxrhlSelectSD:new()
        local params = {layerNum = layerNum, titleStr = getlocal("dailyAnswer_tab1_btn"), width = 540, height = 450, sdCallfun=sdCallfun}
        td:init(params)
    end
    
    local icon0 = G_addSp(cell, ccp(G_SW*0.5, G_SH-630), "acYhrhl_iconBkg2.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=rhFun})
    local selectId = G_getCache("ac_yxrhl_select_idx"..vo.st)
    if selectId and tonumber(selectId) then
        local rd = FormatItem(cfg.choosepool, true, true)[tonumber(selectId)]
        -- G_addSp(icon0, G_getC(icon0), rd.iconbg, {anchorCcp=ccp(0.5,0.5)})
        -- G_addSp(icon0, G_getC(icon0), rd.pic, {anchorCcp=ccp(0.5,0.5)})
        G_addItem(icon0, self.layerNum, G_getC(icon0), 100, rd, {anchorCcp=ccp(0.5,0.5),touchNum=1, isShowTip=false, isShowNum=true})
    else
        G_addSp(icon0, G_getC(icon0), "acYhrhl_icon0.png", {anchorCcp=ccp(0.5,0.5)})
    end

    local icon1 = G_addSp(cell, ccp(G_SW*0.5, G_SH-440), "acYhrhl_iconBkg.png", {anchorCcp=ccp(0.5,0.5)})
    local sp1 = G_addSp(cell, ccp(G_getPx(icon1), G_getPy(icon1)), "acYhrhl_icon1.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(sp1, ccp(G_getW(sp1)-10, 10), "X"..(vo.p1 or 0), 20, {anchorCcp=ccp(1,0)})

    local icon2 = G_addSp(cell, ccp(100, G_SH-710), "acYhrhl_iconBkg.png", {anchorCcp=ccp(0.5,0.5)})
    local sp2 = G_addSp(cell, ccp(G_getPx(icon2), G_getPy(icon2)), "acYhrhl_icon2.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(sp2, ccp(G_getW(sp2)-10, 10), "X"..(vo.p2 or 0), 20, {anchorCcp=ccp(1,0)})

    local icon3 = G_addSp(cell, ccp(G_SW-100, G_SH-710), "acYhrhl_iconBkg.png", {anchorCcp=ccp(0.5,0.5)})
    local sp3 = G_addSp(cell, ccp(G_getPx(icon3), G_getPy(icon3)), "acYhrhl_icon3.png", {anchorCcp=ccp(0.5,0.5)})
    G_addLb(sp3, ccp(G_getW(sp3)-10, 10), "X"..(vo.p3 or 0), 20, {anchorCcp=ccp(1,0)})


    local function rhFun()
        local function sdCallfun()
            self:addBackSprite()
            E_moveTo(sp1, ccp(G_getPx(icon0), G_getPy(icon0)), 0.3)
            E_moveTo(sp2, ccp(G_getPx(icon0), G_getPy(icon0)), 0.3)
            E_moveTo(sp3, ccp(G_getPx(icon0), G_getPy(icon0)), 0.3, function()
                sp1:setOpacity(0)
                sp2:setOpacity(0)
                sp3:setOpacity(0)
                G_addOneEff(self.bgLayer, ccp(G_getPx(icon0), G_getPy(icon0)), 10, "acYxrhl_effb", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=6, isOne=true, callBack=function()
                    self:removeBackSprite()
                    self:updateUI()
                end})    
            end)
        end

        local selectId = G_getCache("ac_yxrhl_select_idx"..vo.st)
        if selectId and tonumber(selectId) then
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yxrhl_select_desc"),28)
            do return end
        end

        require "luascript/script/game/scene/gamedialog/activityAndNote/acYxrhlExchangeSD"
        local td=acYxrhlExchangeSD:new(sdCallfun)
        local params = {layerNum = layerNum, titleStr = getlocal("code_gift"), width = 540, height = 450}
        td:init(params)
    end
    G_addBtn(cell, self.layerNum, ccp(G_SW*0.5, G_SH-(G_isIphone5() and 1100 or 936)), getlocal("ac_yxrhl_btn_rh"), "newUI_btn8.png", "newUI_btn8.png", rhFun, {anchorCcp=ccp(0.5, 0)})
end

function acYxrhlDialog:addBackSprite()
    if self ~= nil and self.bNode ~= nil then
		self.bNode:removeFromParentAndCleanup(true)
		self.bNode = nil
	end

	self.bNode = CCNode:create()
	self.bNode:setPosition(0,0)
	self.bgLayer:addChild(self.bNode,7)

    local backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
    backSprite:setContentSize(CCSizeMake(G_SW,G_SH))
    backSprite:setAnchorPoint(ccp(0,0))
    backSprite:setPosition(ccp(0,0))
    backSprite:setTouchPriority(-(self.layerNum-0)*20-9)
    backSprite:setOpacity(0)
    self.bNode:addChild(backSprite,1)
end

function acYxrhlDialog:removeBackSprite()
    if self ~= nil and self.bNode ~= nil then
		self.bNode:removeFromParentAndCleanup(true)
		self.bNode = nil
	end
end