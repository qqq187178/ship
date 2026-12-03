acLbdbTab3=commonDialog:new()

function acLbdbTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acLbdbTab3:dispose()
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acLbdbTab3:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    self:initTableView()
    return self.bgLayer
end

function acLbdbTab3:initTableView()
    local vo = acLbdbVoApi:getAcVo()
    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.acEt-86400, vo.acEt, ccp(G_SW*0.5, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setString(getlocal("recRewardTime"))
    timeLb2:setColor(G_ColorWhite)
    local paramTb = {{},{},{},{},{},{vo.acCfg.rankLimit}}
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 6, "ac_lbdb_info",{touchNum=9, scale=1, paramTb=paramTb})

  self:updateMyRank()
  -- 防止点穿
    local touchBlockTop2=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 115), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, touchNum=5})
  touchBlockTop2:setVisible(false)

  local function callBack(...)
     return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-220-110),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
  self.tv:setPosition(ccp(0,110))
  self.bgLayer:addChild(self.tv)
  self.tv:setMaxDisToBottomOrTop(120)

end

function acLbdbTab3:eventHandler(handler,fn,idx,cel)
    local acVo = acLbdbVoApi:getAcVo()
    local rankList = acVo.acCfg.rankList
    local cellDataTb = acVo.rankDataList or {}
    local cellW = 613
    local cellH=110
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(cellDataTb)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_SW,cellH+5)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local cellIdx = idx + 1
    local cellData = cellDataTb[cellIdx]
    local rankCfg = rankList[cellIdx]
    if cellData and next(cellData) then
    else
      return cell
    end
    
    -- 背景
    local bgStr = "ac_bbw_rank_bkg"..cellIdx..".png"
    if idx >= 3 then
        bgStr = "ac_bbw_rank_bkg4.png"
    end
    local cellBkg = G_addSp(cell, ccp(G_SW/2, cellH), bgStr, {anchorCcp=ccp(0.5, 1), childNum=1})
    
    local bgWidth = cellBkg:getContentSize().width
    local bgHeight = G_getH(cellBkg)

    -- 排名值
    local lbXTb = {50, 320, 510}
    local rankSpX = lbXTb[1]
    if cellIdx >= 1 and cellIdx <= 3 then
        local rankicon = "common_rank"..cellIdx.."Icon.png"
        local rankNumIcon = G_addSp(cellBkg, ccp(rankSpX, bgHeight*0.5), rankicon, {anchorCcp=ccp(0.5, 0.5), childNum=2})
    else
        local numBg = G_addSp(cellBkg, ccp(rankSpX, bgHeight*0.5), "common_rank4Icon.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
        G_addWrapLb(numBg, getCenterPoint(numBg), cellIdx, 20, 100, {anchorCcp=ccp(0.5, 0.5), lbType="center", lbTypeV="center"})
    end

    local params = {}
    params.posX = 155
    params.posY = bgHeight*0.5
    params.headWidth = 80
    params.parent = cell
    params.pic = cellData[4] or 1
    params.border = cellData[5] or ""
    params.add = cellData[6] or ""
    G_addPhotoCommon(params, true)
    local str = "S" .. cellData[1]
    -- 玩家名字
    local serverLb = G_addWrapLb(cellBkg, ccp(lbXTb[2], bgHeight*0.5 + 15), str, G_getLS(20, 18), 230, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
    local nameLb = G_addWrapLb(cellBkg, ccp(lbXTb[2], bgHeight*0.5 - 15),  cellData[3], G_getLS(20, 18), 230, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=2})
    local valueLb = G_addLb(cellBkg, ccp(lbXTb[3], bgHeight*0.5), getlocal("serverwar_reward_desc2", {FormatNumber(cellData[7])}), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end

function acLbdbTab3:updateMyRank()
  local vo = acLbdbVoApi:getAcVo()
    if self.rankSelfLayer then
        self.rankSelfLayer:removeFromParentAndCleanup(true)
        self.rankSelfLayer = nil
    end
    self.rankSelfLayer = CCLayer:create()
    self.rankSelfLayer:setAnchorPoint(ccp(0,0))
    self.rankSelfLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.rankSelfLayer, 4)

    local rankStr = ""
    local myRank = vo.myRank
    local rankLimit = vo.acCfg.rankList[#vo.acCfg.rankList].range[2]
    if myRank and myRank>=1 and myRank<=rankLimit then
      rankStr= getlocal("shanBattle_myRank",{myRank})
    elseif vo.zjf>=vo.acCfg.rankLimit then
      rankStr = getlocal("shanBattle_myRank",{rankLimit.."+"})
    else
      rankStr = getlocal("backstage30816")
    end

    local myRankBg = G_addSp(self.rankSelfLayer, ccp(G_SW*0.5, 5), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1})
    G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2+10), getlocal("ac_lbdb_rank_zjf",{vo.zjf or 0}), G_getLS(20,16), 350, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
    G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2-10), rankStr, G_getLS(20,16), 350, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

       local function rewardHandler(tag,object)
      if G_checkClickEnable()==false then
        do
          return
        end
      end
      PlayEffect(audioCfg.mouseClick)
      
      local function rewardCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then  

          if sData and sData.data and sData.data.lbdb then
              acLbdbVoApi:updateData(sData.data.lbdb)
          end
          if sData and sData.data and sData.data.reward then
              FormatItem2(sData.data.reward, true, true)
          end
          self.rewardMenu:setEnabled(acLbdbVoApi:checkIfCanRankReward())
        end
      end

      socketHelper:lbdb_recerank(rewardCallback)
    end

    self.rewardMenu = G_addBtn(myRankBg, self.layerNum, ccp(G_getW(myRankBg)-100,G_getH(myRankBg)/2), getlocal("daily_scene_get"), "newUI_btn4.png", "newUI_btn4.png", rewardHandler, {touchNum=6,anchorCcp=ccp(1,0.5),childNum=1})

    local rewardFunc = function()
          local rankList = vo.acCfg.rankList
          local rTb = {}
          for k,v in pairs(rankList) do
              v.rank = v.range
          end

          require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
          local td = acFtyxRankRewardDialog:new()
          local initData = {
              layerNum = self.layerNum+1,
              titleStr = getlocal("ac_jjhd_award"),
              noTouch = true,
              type = "lbdb",
              rankList = rTb,
          }
          td:init(initData)
      end
      G_addBtn(myRankBg,self.layerNum+1,ccp(580,G_getH(myRankBg)/2),"","seaDrillWar_reward1.png","seaDrillWar_reward1.png",rewardFunc,{anchorCcp=ccp(0.5,0.5), touchNum=6})

    self.rewardMenu:setEnabled(acLbdbVoApi:checkIfCanRankReward())
end

function acLbdbTab3:updateUI()
    local acVo = acLbdbVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then
        if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
            if self.tv then
                local recordPoint=self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
                self:updateMyRank()
            end
        end
    end
end

function acLbdbTab3:tick()

end

