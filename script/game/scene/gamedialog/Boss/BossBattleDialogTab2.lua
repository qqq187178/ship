BossBattleDialogTab2={}

function BossBattleDialogTab2:new( ... )
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.parent=nil
    self.bossKiller=nil
    require "luascript/script/game/scene/gamedialog/Boss/BossBattleRewardDialog"
    return nc
end

function BossBattleDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bossKiller = BossBattleVoApi:getBossKiller()
    self:initTableView()
    return self.bgLayer
end

function BossBattleDialogTab2:initTableView()
    local bannerBkg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), "bossBattle_banner.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local bw = G_getW(bannerBkg)
    local bh = G_getH(bannerBkg)
    local vo = dailyActivityVoApi:getActivityVo("boss")
    local st,et = vo.st, vo.et
    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, st, et, ccp(G_SW*0.5, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    -- local rdTb1 = FormatItem(bossCfg.attackHpreward[1], true, true) 
    -- local rdTb2 = FormatItem(bossCfg.attackHpreward[2], true, true) 
    -- local jsStr = ""
    -- local jbStr = ""
    -- for k,v in pairs(rdTb1) do
    --     jsStr = jsStr..v.name..","
    -- end
    -- jsStr = string.sub(jsStr, 0, -2)
    -- for k,v in pairs(rdTb2) do
    --     jbStr = jbStr..v.name..","
    -- end
    -- jbStr = string.sub(jbStr, 0, -2)
    -- local paramTb = {{jsStr,jbStr}, {}}
    -- G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 2, "bossBattle_tab1_info", {touchNum=9, scale=1, paramTb=paramTb})

    G_addLb(bannerBkg, ccp(bw*0.5, 90), getlocal("BossBattle_rankDesc"), 20, {anchorCcp=ccp(0.5,0), fColor=G_ColorBlue})
    self.killerLb = G_addLb(bannerBkg, ccp(bw*0.5, 88), self.bossKiller or getlocal("alliance_info_content"), 20, {anchorCcp=ccp(0.5,1)})

    self:updateMyRank()

    local titleBkg = G_addScale9Sp(self.bgLayer, ccp(10, G_getPy(bannerBkg)-bh+45), "acTopBkg.png", CCRect(0, 0, 0, 0), CCSizeMake(G_SW-20, 36), {anchorCcp=ccp(0,1), childNum=1})
    self.tx1 = 50
    self.tx2 = 220
    self.tx3 = 415
    self.tx4 = 560
    G_addLb(titleBkg, ccp(self.tx1-10, G_getH(titleBkg)*0.5), getlocal("alliance_scene_rank_title"), 20, {anchorCcp=ccp(0.5,0.5)})
    G_addLb(titleBkg, ccp(self.tx2-10, G_getH(titleBkg)*0.5), getlocal("ac_qsjc_rank_playerInfo"), 20, {anchorCcp=ccp(0.5,0.5)})
    G_addLb(titleBkg, ccp(self.tx3-10, G_getH(titleBkg)*0.5), getlocal("BossBattle_damagePoint"), 20, {anchorCcp=ccp(0.5,0.5)})
    G_addLb(titleBkg, ccp(self.tx4-10, G_getH(titleBkg)*0.5), getlocal("alliance_scene_alliance_name_title"), 20, {anchorCcp=ccp(0.5,0.5)})

    self.rankList=BossBattleVoApi:getRankList()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_getPy(titleBkg)-G_getH(titleBkg)-5-110),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,110))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

-- 更新领奖按钮显示
function BossBattleDialogTab2:updateMyRank()
  local state = 1
  if BossBattleVoApi:hadRankReward() == true then
      state = 3
  elseif (BossBattleVoApi:getBossState()~=3 and BossBattleVoApi:canRankReward() == true) then
      state = 2
  else
      state = 1
  end
  if self.rewardBtnState ~= state then

      
  if self.myRankBg then
    self.myRankBg:removeFromParentAndCleanup(true)
    self.myRankBg = nil
  end
      self.rewardBtnState = state
      local function hadReward(tag,object)
      end

      local function getReward(tag,object)
        if G_checkClickEnable()==false then
          do
            return
          end
        end
        --领取奖励
        
        local function RewardCallback(fn,data)
          local ret,sData = base:checkServerData(data)
          if ret == true then
            if sData.data.worldboss then
              BossBattleVoApi:onRefreshData(sData.data.worldboss)
            end
            local reward = BossBattleVoApi:getAllReward()
            if reward then
              local content = {}
              for k,v in pairs(reward) do
                if v and type(v)=="table" then
                  for m,n in pairs(v) do
                    G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
                    table.insert(content,{award=n})
                  end
                end
              end
              self:updateMyRank()
              smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),content,nil,true,self.layerNum+1,nil,true,true,nil,nil,true)
            end
         elseif sData.ret==-1975 then
            local function ListCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data then
                        if self and self.bgLayer then
                            if sData.data.ranklist then
                                BossBattleVoApi:setRankList(sData.data.ranklist,sData.data.kill)
                            end
                            BossBattleVoApi:setFlag(1)
                            if self.tv then
                                self.tv:reloadData()
                            end
                            self:updateRewardBtn()
                        end
                    end
                end
            end
            socketHelper:BossBattleRank(ListCallback)
          end
        end
        socketHelper:BossBattleGetReward(BossBattleVoApi:getMyRank(),RewardCallback)
      end

      local rewardBtn
      if state == 3 then
          rewardBtn =GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",hadReward,3,getlocal("activity_hadReward"),22)
          rewardBtn:setEnabled(false)
      else
        rewardBtn =GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",getReward,3,getlocal("newGiftsReward"),22)
        if state == 2 then
          rewardBtn:setEnabled(true)
        elseif state == 1 then
          rewardBtn:setEnabled(false)
        end
      end
      rewardBtn:setAnchorPoint(ccp(1,0.5))

      local myRankBg = G_addSp(self.bgLayer, ccp(G_SW*0.5, 5), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1})
      self.myRankBg = myRankBg
      G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2+10), getlocal("ac_jjjg_costPNum",{FormatNumber(BossBattleVoApi:getMyselfPoint())}), G_getLS(20,16), 350, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
      local rankStr = BossBattleVoApi:getMyRank()==-1 and getlocal("backstage30816") or BossBattleVoApi:getMyRank()
      G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2-10), getlocal("shanBattle_myRank",{rankStr}), G_getLS(20,16), 350, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

      self.rewardMenu=CCMenu:createWithItem(rewardBtn)
      self.rewardMenu:setPosition(G_getW(myRankBg)-100,G_getH(myRankBg)/2)
      self.rewardMenu:setTouchPriority(-(self.layerNum-1)*20-6)
      myRankBg:addChild(self.rewardMenu) 

      local rewardFunc = function()
        local rankRewardCfg = bossCfg.rankReward
        local rTb = {}
        for k,v in pairs(rankRewardCfg) do
            local temData = {rank=v.range, r=v[1]}
            table.insert(rTb, temData)
        end
        local vo = BossBattleVoApi:getAcVo()
        vo.acCfg={}
        vo.acCfg.rankList = rTb

        require "luascript/script/game/scene/gamedialog/Boss/BossBattleRewardSD"
        local td = BossBattleRewardSD:new()
        local initData = {
            layerNum = self.layerNum+1,
            titleStr = getlocal("ac_jjhd_award"),
            noTouch = true,
            type = "bossbattle",
            rankList = rTb,
        }
        td:init(initData)

        -- require "luascript/script/game/scene/gamedialog/Boss/BossBattleRewardSD"
        -- local td = trioWarRewardSD:new()
        -- local initData = {layerNum = self.layerNum+1, parent=parent, width = 540, height = 630, titleStr = getlocal("award")}
        -- td:init(initData)
    end
    G_addBtn(myRankBg,self.layerNum+1,ccp(580,G_getH(myRankBg)/2),"","seaDrillWar_reward1.png","seaDrillWar_reward1.png",rewardFunc,{anchorCcp=ccp(0.5,0.5), touchNum=6})
  end

end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function BossBattleDialogTab2:eventHandler(handler,fn,idx,cel)
    local cellW = 613
    local cellH=110
   if fn=="numberOfCellsInTableView" then
       return SizeOfTable(self.rankList)

   elseif fn=="tableCellSizeForIndex" then
       local tmpSize =CCSizeMake(G_SW,cellH+5)
       return  tmpSize
       
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()

        local cellIdx = idx + 1
        local rankCfg = self.rankList[idx+1]
        if rankCfg == nil then
          return cell
        end

        local rankStr=cellIdx -- 排名
        local name=rankCfg[3]
        local attNum=tonumber(rankCfg[2])
        local jtName = ""
        if rankCfg[4] ~= nil and rankCfg[4]~="" then
          jtName=rankCfg[4]
        else
          jtName = getlocal("noAlliance")
        end
        local pic = rankCfg[6]
        local bic = rankCfg[7] or ""
        local aic = rankCfg[8] or ""

        local cellBg = G_addSp(cell, ccp(13, cellH), "ac_bbw_rank_bkg4.png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=1})
        if cellIdx < 4 then
            G_addSp(cellBg,ccp(0,0),"seaDrillWar_rank"..cellIdx..".png",{anchorCcp=ccp(0,0), childNum=1})
        else
            G_addLb(cellBg, ccp(43, cellH*0.5+5), cellIdx, 30, {anchorCcp=ccp(0.5,0.5)})
        end

        if pic then
            local params = {}
            params.headWidth = 80
            params.posX = 140
            params.posY = cellH*0.5
            params.parent = cellBg
            params.pic = pic
            params.border = aic
            params.add = bic
            G_addPhotoCommon(params,true)
        end

        G_addWrapLb(cellBg, ccp(200, cellH*0.5), name, G_getLS(20,16), 175, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", fColor=G_ColorBlue})
        G_addLb(cellBg, ccp(400, cellH*0.5), FormatNumber(attNum), 20, {anchorCcp=ccp(0.5,0.5)})
        G_addWrapLb(cellBg, ccp(550, cellH*0.5), jtName, G_getLS(20,16), 135, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center"})

       return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

function BossBattleDialogTab2:refresh()
  if self  then
    self:updateMyRank()
    local killer = BossBattleVoApi:getBossKiller()
    if killer and killer ~= self.bossKiller then
      self.bossKiller =killer
      local killerName = getlocal("alliance_info_content")
      if self.bossKiller then
        killerName = self.bossKiller
      end
      self.killerLb:setString(getlocal("BossBattle_rankDesc",{killerName}))
    end
    if self.tv then
      self.tv:reloadData()
    end
  end
end
function BossBattleDialogTab2:tick()
  
end

function BossBattleDialogTab2:dispose()
    self.rewardBtnState=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.bossKiller=nil
end


