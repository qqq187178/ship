acCuikulaxiuTab2={

}

function acCuikulaxiuTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    return nc
end

function acCuikulaxiuTab2:init(layerNum)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum

    self:initTableView()
    return self.bgLayer
end



function acCuikulaxiuTab2:initTableView()
    local vo = acCuikulaxiuVoApi:getAcVo()
    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW*0.5, G_SH - 160), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb2:setColor(G_ColorWhite)
    local paramTb = {{},{acCuikulaxiuVoApi:getRankMinPoint()}}
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, "activity_cuikulaxiu_rankTip",{touchNum=5, scale=1, paramTb=paramTb})

  local rankStr = ""
  local myRank = acCuikulaxiuVoApi:getMyRank()
  if myRank and myRank>=1 and myRank<=10 then
    rankStr= tostring(myRank)
  else
    rankStr = "10+"
  end

  local myRankBg = G_addSp(self.bgLayer, ccp(G_SW*0.5, 5), "seaDrillWar_myRank.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1})
  G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2+10), getlocal("ac_cklx_rank_subTitle1",{acCuikulaxiuVoApi:getMyPoint() or 0}), G_getLS(20,16), 350, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
  G_addWrapLb(myRankBg, ccp(25, G_getH(myRankBg)/2-10), getlocal("shanBattle_myRank",{rankStr}), G_getLS(20,16), 350, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})

  -- 防止点穿
  --   local touchBlockTop1=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-200), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, touchNum=5})
  -- touchBlockTop1:setVisible(false)
  -- 防止点穿
    local touchBlockTop2=G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 115), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, touchNum=5})
  touchBlockTop2:setVisible(false)

  
  -- local function showInfo()
  --     PlayEffect(audioCfg.mouseClick)
  --     local tabStr={};
  --     local tabColor ={};
  --     local td=smallDialog:new()
  --     local rankRewardCfg = acCuikulaxiuVoApi:getRankRewardCfg()
  --     local rewardTip = ""
  --     for k,v in pairs(rankRewardCfg) do
  --       rewardTip=rewardTip..self:getRankRewardStr(v).."\n"
  --     end
  --     tabStr = {rewardTip,"\n",getlocal("award"),"\n",getlocal("activity_cuikulaxiu_rankTip3"),"\n",getlocal("activity_cuikulaxiu_rankTip2",{acCuikulaxiuVoApi:getRankMinPoint()}),"\n",getlocal("activity_cuikulaxiu_rankTip1"),"\n",getlocal("shuoming")}
  --     local dialog=td:init("PanelPopup.png",CCSizeMake(600,400),CCRect(0, 0, 450, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,{nil,nil,G_ColorGreen,nil,nil,nil,nil,nil,nil,nil,G_ColorGreen,nil},nil,true)
  --     sceneGame:addChild(dialog,self.layerNum+1)
  -- end

  -- local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,11,nil,nil)
  -- --infoItem:setScale(0.8)
  -- infoItem:setAnchorPoint(ccp(1,0.5))
  -- local infoBtn = CCMenu:createWithItem(infoItem);
  -- infoBtn:setAnchorPoint(ccp(1,0.5))
  -- infoBtn:setPosition(G_SW-35,G_SH-190)
  -- infoBtn:setTouchPriority(-(self.layerNum-1)*20-4);
  -- self.bgLayer:addChild(infoBtn,3); 

  local function callBack(...)
     return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-220-110),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
  self.tv:setPosition(ccp(0,110))
  self.bgLayer:addChild(self.tv)
  self.tv:setMaxDisToBottomOrTop(120)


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

          local awardCfg = acCuikulaxiuVoApi:getRewardByRank(myRank)
          if awardCfg then
            local award = FormatItem(awardCfg)
            if award then
              for k,v in pairs(award) do
                G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
              end
              G_showRewardTip(award)
            end
          end
          acCuikulaxiuVoApi:updateHadRankReward()
          acCuikulaxiuVoApi:updateShow()
          self:updateBtShow()
        end
      end

      socketHelper:activityCuikulaxiuRankReward(rewardCallback)
    end

    self.rewardMenu = G_addBtn(myRankBg, self.layerNum, ccp(G_getW(myRankBg)-100,G_getH(myRankBg)/2), getlocal("daily_scene_get"), "newUI_btn4.png", "newUI_btn4.png", rewardHandler, {touchNum=6,anchorCcp=ccp(1,0.5),childNum=1})

    local rewardFunc = function()
          local rankRewardCfg = acCuikulaxiuVoApi:getRankRewardCfg()
          local rTb = {}
          for k,v in pairs(rankRewardCfg) do
              local temData = {rank=v[1], r=v[2]}
              table.insert(rTb, temData)
          end

          vo.acCfg={}
          vo.acCfg.rankList = rTb

          require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
          local td = acFtyxRankRewardDialog:new()
          local initData = {
              layerNum = self.layerNum+1,
              titleStr = getlocal("ac_jjhd_award"),
              noTouch = true,
              type = "cuikulaxiu",
              rankList = rTb,
          }
          td:init(initData)
      end
      G_addBtn(myRankBg,self.layerNum+1,ccp(580,G_getH(myRankBg)/2),"","seaDrillWar_reward1.png","seaDrillWar_reward1.png",rewardFunc,{anchorCcp=ccp(0.5,0.5), touchNum=6})

    self:updateBtShow()

end

function acCuikulaxiuTab2:updateBtShow()
    self.rewardMenu:setEnabled(acCuikulaxiuVoApi:checkIfCanRankReward())
end

function acCuikulaxiuTab2:eventHandler(handler,fn,idx,cel)
    local cellW = 613
    local cellH=110
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(acCuikulaxiuVoApi.rankList)
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_SW,cellH+5)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local acVo = acCuikulaxiuVoApi:getAcVo()
    local cellIdx = idx + 1
    local rankCfg = acCuikulaxiuVoApi.rankList[idx+1]
    if rankCfg == nil then
      return cell
    end

    local rankStr=rankCfg[2] -- 排名
    local name=G_getShowNameForGm(rankCfg[1],rankCfg[4]) --名称
    local levStr=rankCfg[5] -- 等级
    local pointStr=rankCfg[3] -- 军功
    local pic = rankCfg[6]
    local aic = rankCfg[7] or ""
    local bic = rankCfg[8] or ""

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
    G_addLb(cellBg, ccp(420, cellH*0.5), G_LV()..levStr, 20, {anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(cellBg, ccp(550, cellH*0.5), getlocal("ac_cklx_subTitle1")..":"..FormatNumber(pointStr), G_getLS(20,16), 130, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="left"})
    
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
   
  end
end


function acCuikulaxiuTab2:tick()

end

function acCuikulaxiuTab2:getRankRewardStr(reawrdCfg)
  local str = ""
  local awardStr=""
  local rank1
  local rank2
  for k,v in pairs(reawrdCfg) do
    if k ==1 then
      if v[1] and v[2]  then
        rank1 = v[1]
        rank2 = v[2]
      end
    elseif k==2 and v then
      local award = FormatItem(v)
      for k,v in pairs(award) do
            local nameStr=v.name
            if v.type=="c" then
                nameStr=getlocal(v.name,{v.num})
            end
            if k==SizeOfTable(award) then
                awardStr = awardStr..nameStr .. " x" .. v.num
            else
                awardStr = awardStr..nameStr .. " x" .. v.num .. ","
            end
        end
    end
  end
  if rank1 == rank2 then
    str = getlocal("activity_cuikulaxiu_rankToReward",{rank1,awardStr})
  else
    str = getlocal("activity_cuikulaxiu_rankTorankReward",{rank1,rank2,awardStr})
  end
  return str
end

function acCuikulaxiuTab2:dispose()
  self.bgLayer:removeFromParentAndCleanup(true)
  self.bgLayer=nil
  self.tv=nil
  self.layerNum=nil
  self = nil 
end
