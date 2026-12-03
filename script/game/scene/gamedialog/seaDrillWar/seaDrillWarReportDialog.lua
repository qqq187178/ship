seaDrillWarReportDialog = smallDialog:new()

function seaDrillWarReportDialog:new(data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.data = data
    return nc
end

function seaDrillWarReportDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog
    self.plist = {}

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);

    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-11)
    local rect=CCSizeMake(640,(G_SH-660)/2)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,-G_SH/2))
    touchDialogBg1:setAnchorPoint(ccp(0.5,0))
    self.dialogLayer:addChild(touchDialogBg1,1);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-11)
    local rect=CCSizeMake(640,(G_SH-660)/2)
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,G_SH/2))
    touchDialogBg2:setAnchorPoint(ccp(0.5,1))
    self.dialogLayer:addChild(touchDialogBg2,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("allianceWar_battleReport"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-12)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    G_addTv(self.bgLayer,ccp(0,20),self.layerNum,CCSizeMake(self.dialogSize.width,self.dialogSize.height-70),callfun,callfun2,180,#self.data,{anchorCcp=ccp(0,0)})

    if self.data == nil or #self.data == 0 then
        G_addLb(self.bgLayer,ccp(self.dialogSize.width/2,self.dialogSize.height/2),getlocal("serverWarLocal_noData"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end

    return self.dialogLayer
end

function seaDrillWarReportDialog:tvHandler(cell,idx,cellH)
    G_addScale9Sp(cell,ccp(10,2),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(248,cellH-5),{anchorCcp=ccp(0,0)})
    G_addScale9Sp(cell,ccp(530,2),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(248,cellH-5),{anchorCcp=ccp(1,0)})
    G_addSp(cell,ccp(11,cellH-3),"seaDrillWar_blueTitle.png",{anchorCcp=ccp(0,1)})
    G_addSp(cell,ccp(529,cellH-3),"seaDrillWar_redTitle.png",{anchorCcp=ccp(1,1)})
    local data = self.data[idx+1]
    local name1 = data[1].nickname
    local sea1 = string.sub(data[1].area[1],3)
    local seaLv1 = data[1].area[2]
    local team1 = data[1].troops
    local name2 = data[2].nickname
    if data[2].npc then
        local npcCfg = seaDrillWarVoApi:getCfg("npcList")[data[2].npcid]
        if npcCfg.isName == 1 then
            name2 = getlocal("seaDrillWar_npcName",{data[2].npcid})
        else
            name2 = seaDrillWarVoApi:getRobotName(data[2].param[1],data[2].param[2],data[2].param[3])
        end
    end
    local sea2 = string.sub(data[2].area[1],3)
    local seaLv2 = data[2].area[2]
    local team2 = data[2].troops

    local report = data[3]
    local winner = report.r
    -- local name1,sea1,seaLv1,team1,name2,sea2,seaLv2,team2,winner,report = data[1],data[2],data[3],data[4],data[5],data[6],data[7],data[8],data[9],data[10]

    G_addLb(cell,ccp(60,165),name1,G_getLS(20,16),{anchorCcp=ccp(0,1)})
    G_addSp(cell,ccp(220,155),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5),scaleY=0.6,scaleX=0.54})
    G_addSp(cell,ccp(220,155),"seaDrillWar_seaArea"..sea1..".png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
    G_addLb(cell,ccp(250,135),"LV."..seaLv1,18,{anchorCcp=ccp(1,0)})
    local posTb1 = {
        ccp(50,90),
        ccp(125,90),
        ccp(200,90),
        ccp(50,35),
        ccp(125,35),
        ccp(200,35),
    }
    self:removePic()
    for k,v in pairs(team1) do
        local shipInfo = function()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTankInfoDialog"
            seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(v[1])), self.layerNum + 1,nil,nil,nil,seaDrillWarVoApi:getSeaCfg())
        end
        local tank = tankCfg[tonumber(RemoveFirstChar(v[1]))]
        G_addSp(cell,posTb1[k],"seaDrillWar_boatBkg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.37,callFun=shipInfo,layerNum=self.layerNum,touchNum=10})
        -- G_addSp(cell,posTb1[k],tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.2})
        local icon,plist = tankVoApi:getFleetPicSp2(tonumber(RemoveFirstChar(v[1])),shipInfo)
        icon:setPosition(posTb1[k])
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 10)
        icon:setScale(0.37)
        cell:addChild(icon,2)
        self.plist[k] = plist
        G_addLb(cell,ccp(posTb1[k].x+35,posTb1[k].y-30),v[2],16,{anchorCcp=ccp(1,0),childNum=3})
    end

    G_addLb(cell,ccp(330,165),name2,G_getLS(20,16),{anchorCcp=ccp(0,1)})
    G_addSp(cell,ccp(490,155),"seaDrillWar_areaBg.png",{anchorCcp=ccp(0.5,0.5),scaleY=0.6,scaleX=0.54})
    G_addSp(cell,ccp(490,155),"seaDrillWar_seaArea"..sea2..".png",{anchorCcp=ccp(0.5,0.5),scale=0.6})
    G_addLb(cell,ccp(520,135),"LV."..seaLv2,18,{anchorCcp=ccp(1,0)})
    local posTb2 = {
        ccp(340,90),
        ccp(415,90),
        ccp(490,90),
        ccp(340,35),
        ccp(415,35),
        ccp(490,35),
    }
    for k,v in pairs(team2) do
        local shipInfo = function()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/seaDrillWar/seaDrillWarTankInfoDialog"
            seaDrillWarTankInfoDialog:create(nil, tonumber(RemoveFirstChar(v[1])), self.layerNum + 1,nil,nil,nil,seaDrillWarVoApi:getSeaCfg(sea2,seaLv2))
        end
        local tank = tankCfg[tonumber(RemoveFirstChar(v[1]))]
        G_addSp(cell,posTb2[k],"seaDrillWar_boatBkg"..math.ceil(tank.troopLevel)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.37,callFun=shipInfo,layerNum=self.layerNum,touchNum=10})
        G_addSp(cell,posTb2[k],tank.iconBig,{anchorCcp=ccp(0.5,0.5),scale=0.2})
        G_addLb(cell,ccp(posTb2[k].x+35,posTb2[k].y-30),v[2],16,{anchorCcp=ccp(1,0)})
    end

    if winner == 1 then
        G_addSp(cell,ccp(10,0),"seaDrillWar_winKuang.png",{anchorCcp=ccp(0,0)})
        G_addSp(cell,ccp(5,185),"seaDrillWar_cup.png",{anchorCcp=ccp(0,1)})
    else
        G_addSp(cell,ccp(530,0),"seaDrillWar_winKuang.png",{anchorCcp=ccp(1,0)})
        G_addSp(cell,ccp(277,185),"seaDrillWar_cup.png",{anchorCcp=ccp(0,1)})
    end

    local replay = function()
        -- local report1=G_Json.decode(report)
        report.p[1][1] = name2
        local data={data={report=report},isAttacker=true,isReport=true}
        G_dayin(report)
        battleScene:initData(data)
    end
    G_addBtn(cell,self.layerNum,ccp(270,80),"","seaDrillWar_play.png","seaDrillWar_play.png",replay,{anchorCcp=ccp(0.5,0.5)})
end

function seaDrillWarReportDialog:removePic()
    for k,v in pairs(self.plist) do
        if v and v.plist then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end    
end

function seaDrillWarReportDialog:dispose()
    self:removePic()
end