ladderRankVo={}
function ladderRankVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.id=0			--用户或者军团id
    nc.score=0		--用户或者军团积分
    nc.name=""		--用户或者军团名称
    nc.fight=0		--用户或者军团战力
    nc.sid=0			--所在服务器id
    nc.rank=0			--排名
    nc.servername="" 	--服务器名称
    nc.pic=nil -- 头像、框、挂件 或  军团旗帜
    return nc
end

--  id,得分，名称，战力，区服
function ladderRankVo:initWithData(data,rank,dataType)
	self.rank=rank
	if data then
		if data[1] then
			self.id=data[1]
		end
		if data[2] then
			self.score=data[2]
		end
		if data[3] then
			self.name=data[3]
		end
		if data[4] then
			self.fight=data[4]
		end
		if data[5] then
			self.sid=data[5]
			self.servername=GetServerNameByID(self.sid)
		end
		if data[6] then
			if dataType==1 then
				-- 第一位是头像id，第二位是头像框id，第三位是挂件id
				self.pic = { data[6][1],{data[6][2],data[6][3]} }
			elseif dataType==2 then
				self.pic = data[6]
			end
		end
	end
end
