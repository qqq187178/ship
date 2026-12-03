acHhzfFighRankTab1=commonDialog:new()

function acHhzfFighRankTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end


function acHhzfFighRankTab1:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acHhzfFighRankTab1:init(layerNum,parent,ranks)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.ranks=ranks[1]

    self:initTableView()

    return self.bgLayer
end

function acHhzfFighRankTab1:initTableView()
    -- G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 6, "ac_mmmy_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}}, touchNum=7})
    local vo = acHhzfVoApi:getAcVo()
    local bannerSp = G_addSp(self.bgLayer, ccp(G_SW*0.5,G_SH-80), "ac_hhzf_fight_rank_banner.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    local sy = G_getPy(bannerSp) - G_getH(bannerSp)
    local topBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, sy), "ac_hhzf_content_bkg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW-20, 35), {anchorCcp=ccp(0.5,1), childNum=1})
    G_addLb(topBkg, ccp(50, G_getH(topBkg)*0.5), getlocal("alliance_scene_rank"), 20, {anchorCcp=ccp(0.5, 0.5)}) 
    G_addLb(topBkg, ccp(280, G_getH(topBkg)*0.5), getlocal("ac_hhzf_fight_rank_lb1"), 20, {anchorCcp=ccp(0.5, 0.5)}) 
    G_addLb(topBkg, ccp(500, G_getH(topBkg)*0.5), getlocal("ac_hhzf_fight_rank_lb6"), 20, {anchorCcp=ccp(0.5, 0.5)})
    sy = sy - G_getH(topBkg)-10

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, sy-100),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(0,100))
    self.bgLayer:addChild(self.tv,5)

    local myScore = 0
    local myRank = -1
    for k,v in pairs(self.ranks) do
        if tonumber(v[2])==tonumber(playerVoApi:getUid()) then
            myScore = v[7]
            myRank = k
        end
    end
    local myBkg=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "newUI_bkg3.png", CCRect(14,14,1,1), CCSizeMake(G_SW-10, 100), {anchorCcp=ccp(0.5, 0), childNum=1})
    G_addLb(myBkg,ccp(30, G_getH(myBkg)*0.5+5),getlocal("ac_hhzf_fight_rank_lb5", {vo.point}),20, {anchorCcp=ccp(0,0)})
    G_addLb(myBkg,ccp(30, G_getH(myBkg)*0.5-5),getlocal("ac_hhzf_fight_rank_lb4", {myRank==-1 and getlocal("dimensionalWar_out_of_rank") or myRank}),20, {anchorCcp=ccp(0,1)})
    G_addSp(myBkg,ccp(G_SW-36,G_getH(myBkg)*0.5),"common_btn_reward.png",{callFun = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfRankSD"
        local sDialog = acHhzfRankSD:new()
        sDialog:init(self.layerNum + 1)
    end,layerNum = self.layerNum ,anchorCcp=ccp(1,0.5),  touchNum=5})
end

function acHhzfFighRankTab1:eventHandler(handler,fn,idx,cel)
    local ch = 110
    if fn=="numberOfCellsInTableView" then
        return #self.ranks
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_SW, ch)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cfg = acHhzfVoApi:getCfg().occupyRank[idx+1]
        local info = self.ranks[idx+1]

        local rankbgstr = "ac_hhzf_rank_bkg"..(idx+1)..".png"
        local rankIconStr = "common_rank"..(idx+1).."Icon.png"
        if idx >= 3 then
            rankbgstr = "ac_hhzf_rank_bkg4.png"
            rankIconStr = "common_rank4Icon.png"
        end
        local backBg = G_addSp(cell, ccp(G_SW*0.5, 110), rankbgstr, {anchorCcp=ccp(0.5, 1)})
        local ranksmall = G_addSp(backBg, ccp(10, 55), rankIconStr, {anchorCcp=ccp(0, 0.5)})
        if idx>=3 then
            ranksmall:setPositionX(20)
            G_addLb(ranksmall, ccp(G_getW(ranksmall)*0.5, G_getH(ranksmall)*0.5 - 4), idx+1, 24, {anchorCcp=ccp(0.5, 0.5)})
        end

        local params = {}
        params.posX = 100
        params.posY = ch - (ch-80)*0.5
        params.headWidth = 80
        params.parent = backBg
        params.pic = info[4]
        params.add = info[5] or ""
        params.border = info[6] or ""
        local photoBgSp = G_addPhotoCommon(params)

        G_addLb(backBg, ccp(280, ch*0.5), "S"..info[1].." "..info[3], 20, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorEquipBlue})
        G_addLb(backBg, ccp(500, ch*0.5), FormatNumber(info[7]), 20, {anchorCcp=ccp(0.5, 0.5)})

        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acHhzfFighRankTab1:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
       
    end
end

function acHhzfFighRankTab1:tick()
end
