acRecruitPanel1=commonDialog:new()

function acRecruitPanel1:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function acRecruitPanel1:showDialog(layerNum)
    local function ttcallFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local acVo = dailyActivityVoApi:getActivityVo("recruit")
            acVo:updateSpecialData(sData.data.recruit)

            local td = acRecruitPanel1:new()
            local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("ac_recruit_btn1"),true,layerNum + 1)
            sceneGame:addChild(dialog,layerNum)
        end
    end
    socketHelper:recruit_find(ttcallFun)
end

function acRecruitPanel1:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setScale(1.03)
    end

    local vo = acRecruitVoApi:getAcVo()
    self.tvLen=#vo.find
    self.tvH=120
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,G_VisibleSizeHeight-120), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 30)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:update()
end

function acRecruitPanel1:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        self:initCell(cell,idx)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acRecruitPanel1:initCell(cell,idx)
    local vo=acRecruitVoApi:getAcVo()
    local cfg=vo.find[idx+1]
    -- "apic":"",
    -- "bpic":"",
    -- "level":100,
    -- "zid":8,
    -- "nickname":"凯理埃玛得利",
    -- "vip":10,
    -- "pic":201,
    -- "uid":8000007,
    -- "gems":3000

    -- cfg={apic=1,bpic=1,uid=8000007,level=1,pic=201,vip=12,name="abc",serverId="999"}
    
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_recruit_item_bkg.png", CCRect(13, 50, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.tvH-5))
    backSprie:setPosition(20, self.tvH-5)
    backSprie:setAnchorPoint(ccp(0, 1))
    backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    cell:addChild(backSprie, 1)
    
    local playerPic = playerVoApi:getPlayerPhotoSpGroup(cfg.apic,cfg.bpic,"Icon_BG.png",nil,cfg.uid)
    playerPic:setAnchorPoint(ccp(0,0))
    playerPic:setPosition(ccp(10,10))
    playerPic:setScale(100/playerPic:getContentSize().width)
    backSprie:addChild(playerPic)

    G_addLb(backSprie, ccp(120,10), getlocal("ac_recruit_lb2",{cfg.zid}), 22, {anchorCcp=ccp(0,0)})
    G_addLb(backSprie, ccp(120,40), G_LV()..cfg.level, 22, {anchorCcp=ccp(0,0)})
    G_addLb(backSprie, ccp(120,70), cfg.nickname, 22, {anchorCcp=ccp(0,0)})
    G_addSp(backSprie, ccp(backSprie:getContentSize().width-60,self.tvH*0.5-2), "Vip"..cfg.vip..".png", {anchorCcp=ccp(0.5,0.5)})

end

function acRecruitPanel1:update()
    local vo = acRecruitVoApi:getAcVo()
    local cfg = vo.acCfg
    
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function acRecruitPanel1:dispose()
    
end
